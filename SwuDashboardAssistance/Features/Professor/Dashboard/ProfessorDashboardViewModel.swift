import SwiftUI
import Combine
import Supabase

@MainActor
public class ProfessorDashboardViewModel: ObservableObject {
    @Published public var todayClasses: [CourseSession] = []
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    
    public init() {
        Task {
            await fetchClasses()
        }
    }
    
    public func fetchClasses() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let dbCourses: [DBCourse] = try await supabase
                .from("courses")
                .select("*, enrollments(count)")
                .execute()
                .value
            
            var updatedCourses: [CourseSession] = []
            
            for db in dbCourses {
                let calendar = Calendar.current
                let startOfDay = calendar.startOfDay(for: Date())
                let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
                
                let formatter = ISO8601DateFormatter()
                formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                let startString = formatter.string(from: startOfDay)
                let endString = formatter.string(from: endOfDay)
                
                let attendanceCount: Int = try await supabase
                    .from("attendance_records")
                    .select("*", head: true, count: .exact)
                    .eq("course_id", value: db.id.uuidString)
                    .gte("check_in_time", value: startString)
                    .lt("check_in_time", value: endString)
                    .execute()
                    .count ?? 0
                
                updatedCourses.append(CourseSession(
                    id: db.id.uuidString,
                    courseCode: db.course_code,
                    courseName: db.course_name,
                    room: "TBD",
                    startTime: Date(),
                    endTime: Date().addingTimeInterval(10800),
                    enrolledStudents: db.enrollments?.first?.count ?? 0,
                    attendedToday: attendanceCount
                ))
            }
            
            self.todayClasses = updatedCourses
        } catch {
            print("Error fetching classes for dashboard: \(error)")
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
