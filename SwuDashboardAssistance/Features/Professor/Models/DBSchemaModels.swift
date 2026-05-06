import Foundation

// --- Supabase Response Models ---

public struct DBEnrollmentStudentDetail: Decodable {
    public let profiles: DBProfileDetailed?
    public let profilesArray: [DBProfileDetailed]?
    
    enum CodingKeys: String, CodingKey {
        case profiles
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let single = try? container.decode(DBProfileDetailed.self, forKey: .profiles) {
            self.profiles = single
            self.profilesArray = nil
        } else if let array = try? container.decode([DBProfileDetailed].self, forKey: .profiles) {
            self.profiles = nil
            self.profilesArray = array
        } else {
            self.profiles = nil
            self.profilesArray = nil
        }
    }
}

public struct DBProfileDetailed: Decodable {
    public let id: UUID
    public let full_name: String
    public let student_id: String
    public let faculty: String
    public let department: String?
}

public struct DBCourse: Decodable {
    public let id: UUID
    public let course_code: String
    public let course_name: String
    public let professor_id: UUID?
    public let enrollments: [DBEnrollmentCount]?
}

public struct DBEnrollmentCount: Decodable {
    public let count: Int
}

public struct DBProfile: Decodable {
    public let full_name: String
}

public struct DBProfileId: Decodable {
    public let id: UUID
}

public struct DBAttendanceRecordWithProfile: Decodable {
    public let id: UUID
    public let course_id: UUID
    public let student_id: UUID
    public let check_in_time: String
    public let status: String
    public let profiles: DBProfileDetailed?
    public let profilesArray: [DBProfileDetailed]?
    
    enum CodingKeys: String, CodingKey {
        case id, course_id, student_id, check_in_time, status, profiles
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.course_id = try container.decode(UUID.self, forKey: .course_id)
        self.student_id = try container.decode(UUID.self, forKey: .student_id)
        self.check_in_time = try container.decode(String.self, forKey: .check_in_time)
        self.status = try container.decode(String.self, forKey: .status)
        
        if let single = try? container.decode(DBProfileDetailed.self, forKey: .profiles) {
            self.profiles = single
            self.profilesArray = nil
        } else if let array = try? container.decode([DBProfileDetailed].self, forKey: .profiles) {
            self.profiles = nil
            self.profilesArray = array
        } else {
            self.profiles = nil
            self.profilesArray = nil
        }
    }
}

