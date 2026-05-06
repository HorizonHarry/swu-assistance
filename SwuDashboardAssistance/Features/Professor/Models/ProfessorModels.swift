import Foundation

public struct ProfessorProfile: Codable, Equatable {
    public let professorId: String
    public let name: String
    public let faculty: String
    public let department: String
    
    public init(professorId: String, name: String, faculty: String, department: String) {
        self.professorId = professorId
        self.name = name
        self.faculty = faculty
        self.department = department
    }
}

public struct CourseSession: Identifiable, Codable, Equatable {
    public let id: String
    public let courseCode: String
    public let courseName: String
    public let room: String
    public let startTime: Date
    public let endTime: Date
    public let enrolledStudents: Int
    public let attendedToday: Int?
    
    public init(id: String = UUID().uuidString, courseCode: String, courseName: String, room: String, startTime: Date, endTime: Date, enrolledStudents: Int, attendedToday: Int? = nil) {
        self.id = id
        self.courseCode = courseCode
        self.courseName = courseName
        self.room = room
        self.startTime = startTime
        self.endTime = endTime
        self.enrolledStudents = enrolledStudents
        self.attendedToday = attendedToday
    }
}

public struct AttendanceRecord: Identifiable, Codable, Equatable {
    public let id: String
    public let courseSessionId: String
    public let studentId: String
    public let studentName: String
    public let timestamp: Date
    public let status: AttendanceStatus
    
    public enum AttendanceStatus: String, Codable, Equatable {
        case present = "present"
        case late = "late"
        case absent = "absent"
    }
    
    public init(id: String = UUID().uuidString, courseSessionId: String, studentId: String, studentName: String, timestamp: Date, status: AttendanceStatus = .present) {
        self.id = id
        self.courseSessionId = courseSessionId
        self.studentId = studentId
        self.studentName = studentName
        self.timestamp = timestamp
        self.status = status
    }
}
