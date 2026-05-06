import Foundation
import Supabase
import Combine

@MainActor
public class ProfessorClassesViewModel: ObservableObject {
    @Published public var courses: [CourseSession] = []
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    
    public init() {}
    
    public func fetchCourses() async {
        isLoading = true
        errorMessage = nil
        print("DEBUG: Starting fetchCourses...")
        
        // --- Try Supabase First ---
        do {
            let response: [DBCourse] = try await supabase
                .from("courses")
                .select("*, enrollments(count)")
                .execute()
                .value
            
            if !response.isEmpty {
                print("DEBUG: Decoded \(response.count) courses from Supabase.")
                
                var updatedCourses: [CourseSession] = []
                
                for db in response {
                    // Fetch attendance count for today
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
                    
                    // We should probably add attendanceCount to CourseSession model
                    // For now, it's just being fetched.
                }
                
                self.courses = updatedCourses
                isLoading = false
                return
            }
        } catch {
            print("DEBUG: Supabase fetch error: \(error)")
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
