import Foundation

public class ProfessorRepository {
    public init() {}
    
    // In a real app, this would hit the Supabase database.
    // We use mock data for now.
    public func findProfessor(by id: String) async throws -> (password: String, profile: ProfessorProfile)? {
        // Mock valid professor ID pattern, e.g., starting with 'pf'
        guard id.lowercased().hasPrefix("pf") else {
            return nil
        }
        
        let profile = ProfessorProfile(
            professorId: id.lowercased(),
            name: "Dr. Jane Doe",
            faculty: "College of Social Communication Innovation",
            department: "Interactive and Multimedia Design"
        )
        
        return (password: "12345", profile: profile)
    }
}
