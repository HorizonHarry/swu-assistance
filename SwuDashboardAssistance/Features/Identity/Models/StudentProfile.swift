import Foundation

public struct StudentProfile {
    public let studentId: String
    public let name: String
    public let faculty: String
    public let major: String
    
    public init(studentId: String, name: String, faculty: String, major: String) {
        self.studentId = studentId
        self.name = name
        self.faculty = faculty
        self.major = major
    }
}
