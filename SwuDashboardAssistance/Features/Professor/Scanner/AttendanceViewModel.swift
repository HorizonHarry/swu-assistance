import Foundation
import SwiftUI
import Combine
import Supabase

@MainActor
public class AttendanceViewModel: ObservableObject {
    @Published public var courses: [CourseSession] = []
    /// Live attendance records keyed by courseId — always reflects what is in Supabase for the selected date.
    @Published public var attendanceData: [String: [AttendanceRecord]] = [:]
    /// Enrolled students keyed by courseId.
    @Published public var roster: [String: [StudentProfile]] = [:]
    @Published public var isLoadingRoster = false
    @Published public var isLoading = false
    @Published public var errorMessage: String? = nil

    // Date formatters (created once)
    private let iso8601Formatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private let dateOnlyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()
    private let flexFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        // Without fractional seconds — fallback parser
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    public init() {
        Task { await fetchInitialData() }
    }

    // MARK: - Fetch Courses

    public func fetchInitialData() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let dbCourses: [DBCourse] = try await supabase
                .from("courses")
                .select("*, enrollments(count)")
                .execute()
                .value

            self.courses = dbCourses.map { db in
                CourseSession(
                    id: db.id.uuidString,
                    courseCode: db.course_code,
                    courseName: db.course_name,
                    room: "TBD",
                    startTime: Date(),
                    endTime: Date().addingTimeInterval(10800),
                    enrolledStudents: db.enrollments?.first?.count ?? 0
                )
            }
        } catch {
            print("AttendanceVM: Error fetching courses — \(error)")
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Fetch Roster

    /// Fetches enrolled students for a course. Cached after first load.
    public func fetchRoster(for courseId: String) async {
        if roster[courseId] != nil { return }

        isLoadingRoster = true
        defer { isLoadingRoster = false }

        do {
            let response: [DBEnrollmentStudentDetail] = try await supabase
                .from("enrollments")
                .select("profiles(*)")
                .eq("course_id", value: courseId)
                .execute()
                .value

            let students: [StudentProfile] = response.compactMap { item in
                let profile: DBProfileDetailed?
                if let p = item.profiles { profile = p }
                else if let arr = item.profilesArray, let first = arr.first { profile = first }
                else { return nil }
                guard let p = profile else { return nil }
                return StudentProfile(
                    studentId: p.student_id,
                    name: p.full_name,
                    faculty: p.faculty,
                    major: p.department ?? "N/A"
                )
            }
            self.roster[courseId] = students.sorted { $0.studentId < $1.studentId }
        } catch {
            print("AttendanceVM: Error fetching roster — \(error)")
        }
    }

    // MARK: - Fetch Attendance Records (by date)

    /// Fetches all attendance records for `courseId` on the calendar date of `date`.
    /// Uses the `class_date` column for exact day matching — no timezone edge cases.
    public func fetchAttendanceRecords(for courseId: String, on date: Date) async {
        isLoading = true
        defer { isLoading = false }

        let classDateString = dateOnlyFormatter.string(from: date)
        print("AttendanceVM: Fetching records for course=\(courseId) date=\(classDateString)")

        do {
            let response: [DBAttendanceRecordWithProfile] = try await supabase
                .from("attendance_records")
                .select("*, profiles(*)")
                .eq("course_id", value: courseId)
                .eq("class_date", value: classDateString)
                .execute()
                .value

            let records: [AttendanceRecord] = response.compactMap { item in
                let profile: DBProfileDetailed?
                if let p = item.profiles { profile = p }
                else if let arr = item.profilesArray, let first = arr.first { profile = first }
                else {
                    print("AttendanceVM: Warning — attendance record \(item.id) has no profile")
                    return nil
                }
                guard let p = profile else { return nil }

                let timestamp = parseTimestamp(item.check_in_time)
                return AttendanceRecord(
                    id: item.id.uuidString,
                    courseSessionId: courseId,
                    studentId: p.student_id,
                    studentName: p.full_name,
                    timestamp: timestamp
                )
            }

            print("AttendanceVM: Loaded \(records.count) records for \(classDateString)")
            withAnimation {
                self.attendanceData[courseId] = records.sorted { $0.studentId < $1.studentId }
            }
        } catch {
            print("AttendanceVM: Error fetching records — \(error)")
        }
    }

    // MARK: - Pending students (not yet checked in today)

    public func getPendingStudents(for courseId: String) -> [StudentProfile] {
        let allStudents = roster[courseId] ?? []
        let checkedInIds = Set((attendanceData[courseId] ?? []).map { $0.studentId })
        return allStudents.filter { !checkedInIds.contains($0.studentId) }
    }

    // MARK: - Check-In

    /// Public entry point called from the UI. `date` is the DatePicker's selected date.
    public func checkIn(studentId: String, studentName: String, courseId: String, date: Date = Date()) {
        Task {
            await performCheckIn(studentId: studentId, manualName: studentName, courseId: courseId, selectedDate: date)
        }
    }

    private func performCheckIn(studentId: String, manualName: String, courseId: String, selectedDate: Date) async {
        guard let courseUUID = UUID(uuidString: courseId) else {
            print("AttendanceVM: Invalid courseId UUID")
            return
        }

        // 1. Prevent duplicates against current in-memory state (already fetched from DB)
        if attendanceData[courseId]?.contains(where: { $0.studentId == studentId }) == true {
            ToastCenter.shared.error("เช็คชื่อซ้ำ", subtitle: "รหัส \(studentId) เช็คชื่อไปแล้ว")
            return
        }

        do {
            // 2. Resolve academic student ID → profile UUID
            print("AttendanceVM: Looking up student_id='\(studentId)' in profiles...")
            let profiles: [DBProfileId] = try await supabase
                .from("profiles")
                .select("id")
                .eq("student_id", value: studentId)
                .execute()
                .value

            print("AttendanceVM: Found \(profiles.count) profile(s) for student_id='\(studentId)'")

            guard let studentUUID = profiles.first?.id else {
                print("AttendanceVM: No profile UUID found for student_id='\(studentId)'")
                ToastCenter.shared.error("ไม่พบรหัสนิสิต", subtitle: "ไม่มีรหัส \(studentId) ในระบบ")
                return
            }

            print("AttendanceVM: Resolved student UUID = \(studentUUID)")

            // 3. Build the timestamp: use the selected calendar date + current clock time
            let now = Date()
            let calendar = Calendar.current
            var components = calendar.dateComponents([.year, .month, .day], from: selectedDate)
            let timeComps = calendar.dateComponents([.hour, .minute, .second], from: now)
            components.hour = timeComps.hour
            components.minute = timeComps.minute
            components.second = timeComps.second
            let finalTimestamp = calendar.date(from: components) ?? now

            let timestampString = iso8601Formatter.string(from: finalTimestamp)
            let classDateString = dateOnlyFormatter.string(from: finalTimestamp)

            let recordId = UUID()

            // 4. INSERT into Supabase attendance_records
            try await supabase
                .from("attendance_records")
                .insert([
                    "id": recordId.uuidString,
                    "course_id": courseUUID.uuidString,
                    "student_id": studentUUID.uuidString,
                    "check_in_time": timestampString,
                    "class_date": classDateString,
                    "status": "present"
                ])
                .execute()

            print("AttendanceVM: Inserted record \(recordId) for student \(studentId) on \(classDateString)")

            // 5. Optimistically add to local state immediately (great UX)
            let newRecord = AttendanceRecord(
                id: recordId.uuidString,
                courseSessionId: courseId,
                studentId: studentId,
                studentName: manualName,
                timestamp: finalTimestamp
            )
            withAnimation {
                if self.attendanceData[courseId] == nil {
                    self.attendanceData[courseId] = [newRecord]
                } else {
                    self.attendanceData[courseId]?.append(newRecord)
                    self.attendanceData[courseId]?.sort { $0.studentId < $1.studentId }
                }
            }

            ToastCenter.shared.success("เช็คชื่อสำเร็จ ✓", subtitle: "\(manualName) · \(classDateString)")

        } catch {
            let errMsg = error.localizedDescription
            print("AttendanceVM: Check-in DB error — \(error)")
            print("AttendanceVM: Error description — \(errMsg)")
            ToastCenter.shared.error("บันทึกไม่สำเร็จ", subtitle: errMsg)
        }
    }

    // MARK: - Helpers

    private func parseTimestamp(_ raw: String) -> Date {
        if let d = iso8601Formatter.date(from: raw) { return d }
        if let d = flexFormatter.date(from: raw) { return d }
        print("AttendanceVM: Could not parse timestamp '\(raw)'")
        return Date()
    }
}

// Extension to help with date calculations
extension Calendar {
    func addingType(_ component: Calendar.Component, value: Int, to date: Date) -> Date? {
        return self.date(byAdding: component, value: value, to: date)
    }
}
