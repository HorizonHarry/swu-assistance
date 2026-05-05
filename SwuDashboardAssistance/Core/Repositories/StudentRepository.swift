import Foundation

struct SupabaseStudentRow: Decodable {
    let username: String
    let password: String
    let studentId: String
    let name: String
    let faculty: String
    let major: String
    let year: String?
    let gpa: Double?
    let creditsEarned: Int?
    let creditsRequired: Int?
    
    enum CodingKeys: String, CodingKey {
        case username, password, name, faculty, major, year, gpa
        case studentId = "student_id"
        case creditsEarned = "credits_earned"
        case creditsRequired = "credits_required"
    }
    
    var profile: StudentProfile {
        return StudentProfile(
            studentId: studentId,
            name: name,
            faculty: faculty,
            major: major,
            year: year ?? "3",
            gpa: gpa ?? 3.50,
            creditsEarned: creditsEarned ?? 90,
            creditsRequired: creditsRequired ?? 135
        )
    }
}

public class StudentRepository {
    public init() {}
    
    public func findStudent(by id: String) async throws -> (password: String, profile: StudentProfile)? {
        guard let url = URL(string: "\(APIConfig.supabaseURL)/rest/v1/students?username=eq.\(id.lowercased())&select=*") else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(APIConfig.supabaseAnonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(APIConfig.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            print("Supabase API Error: Status \(String(describing: (response as? HTTPURLResponse)?.statusCode))")
            return nil
        }
        
        let decoder = JSONDecoder()
        let rows = try decoder.decode([SupabaseStudentRow].self, from: data)
        
        if let row = rows.first {
            return (password: row.password, profile: row.profile)
        }
        
        return nil
    }
    
    public func getAllProfiles() async throws -> [StudentProfile] {
        guard let url = URL(string: "\(APIConfig.supabaseURL)/rest/v1/students?select=*") else {
            return []
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(APIConfig.supabaseAnonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(APIConfig.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            return []
        }
        
        let decoder = JSONDecoder()
        let rows = try decoder.decode([SupabaseStudentRow].self, from: data)
        return rows.map { $0.profile }
    }
}
