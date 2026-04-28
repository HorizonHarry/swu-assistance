import Foundation

public struct StudentDatabase {
    // จำลอง Database ของนิสิตทั้งหมดในระบบ
    public static let students: [String: (password: String, profile: StudentProfile)] = [
        "co661010195": (
            password: "12345",
            profile: StudentProfile(
                studentId: "661010195",
                name: "Siwakorn P.",
                faculty: "College of Social Communication Innovation",
                major: "Interactive and Multimedia Design"
            )
        ),
        "en661010001": (
            password: "12345",
            profile: StudentProfile(
                studentId: "661010001",
                name: "Somchai S.",
                faculty: "Faculty of Engineering",
                major: "Computer Engineering"
            )
        ),
        "me661010999": (
            password: "12345",
            profile: StudentProfile(
                studentId: "661010999",
                name: "Jane Doe",
                faculty: "Faculty of Medicine",
                major: "Medicine"
            )
        )
    ]
}

public class StudentRepository {
    public init() {}
    
    public func findStudent(by id: String) -> (password: String, profile: StudentProfile)? {
        return StudentDatabase.students[id.lowercased()]
    }
    
    public func getAllProfiles() -> [StudentProfile] {
        return StudentDatabase.students.values.map { $0.profile }
    }
}
