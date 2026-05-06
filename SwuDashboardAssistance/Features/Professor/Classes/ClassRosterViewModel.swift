import Foundation
import Supabase
import Combine

@MainActor
public class ClassRosterViewModel: ObservableObject {
    @Published public var students: [StudentProfile] = []
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    
    private let courseId: String
    
    public init(courseId: String) {
        self.courseId = courseId
    }
    
    public func fetchRoster() async {
        isLoading = true
        errorMessage = nil
        
        do {
            print("DEBUG: Fetching roster for course: \(courseId)")
            let response: [DBEnrollmentStudentDetail] = try await supabase
                .from("enrollments")
                .select("profiles(*)")
                .eq("course_id", value: courseId)
                .execute()
                .value
            
            print("DEBUG: Supabase returned \(response.count) enrollment rows")
            
            self.students = response.compactMap { item in
                // Handle both object and array response for safety
                let profile: DBProfileDetailed?
                if let p = item.profiles {
                    profile = p
                } else if let pArray = item.profilesArray, let first = pArray.first {
                    profile = first
                } else {
                    print("DEBUG: Profile data missing for an enrollment row")
                    return nil
                }
                
                guard let p = profile else { return nil }
                
                return StudentProfile(
                    studentId: p.student_id,
                    name: p.full_name,
                    faculty: p.faculty,
                    major: p.department ?? "N/A"
                )
            }
            
            print("DEBUG: Successfully mapped \(self.students.count) student profiles")
            
        } catch {
            print("DEBUG: Error fetching roster: \(error)")
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}


