import Foundation

public struct StudentProfile {
    public let studentId: String
    public let name: String
    public let faculty: String
    public let major: String
    public let year: String
    public let gpa: Double
    public let creditsEarned: Int
    public let creditsRequired: Int
    
    public init(studentId: String, name: String, faculty: String, major: String, year: String = "3", gpa: Double = 3.50, creditsEarned: Int = 90, creditsRequired: Int = 135) {
        self.studentId = studentId
        self.name = name
        self.faculty = faculty
        self.major = major
        self.year = year
        self.gpa = gpa
        self.creditsEarned = creditsEarned
        self.creditsRequired = creditsRequired
    }
}
