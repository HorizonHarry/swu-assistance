import Foundation

public class MockDataStore: SWUDataServiceProtocol {
    
    public init() {}
    
    public func fetchFacilities() -> [Facility] {
        return [
            Facility(id: UUID(), name: "SWU Fitness Center", campus: "Ongkharak", category: "Sport", description: "ฟิตเนสครบวงจร พร้อมสระว่ายน้ำ", location: "อาคารกีฬา 1", density: 40, isFree: true),
            Facility(id: UUID(), name: "Central Library Floor 3", campus: "Prasarnmit", category: "Academic", description: "พื้นที่อ่านหนังสือและค้นคว้า", location: "อาคาร 400 ล้าน", density: 85, isFree: true),
            Facility(id: UUID(), name: "COSCI Common Space", campus: "Prasarnmit", category: "Collaboration", description: "ที่นั่งทำงานสำหรับเด็กนวัต", location: "ตึกนวัตกรรม (อาคาร 15)", density: 20, isFree: true)
        ]
    }
    
    public func fetchOpportunities() -> [Opportunity] {
        return [
            Opportunity(id: UUID(), title: "โครงการแลกเปลี่ยน Juniata College", subtitle: "สหรัฐอเมริกา", type: "Exchange", tags: ["Exchange", "Scholarship"], deadline: Date().addingTimeInterval(86400 * 5), requiredGPA: 3.0),
            Opportunity(id: UUID(), title: "Startup Incubation by SWU", subtitle: "สร้างนวัตกรรมใหม่", type: "Activity", tags: ["Tech", "Business"], deadline: Date().addingTimeInterval(86400 * 10), requiredGPA: nil)
        ]
    }
    
    public func fetchUserStat() -> UserStat {
        return UserStat(totalHoursSaved: 45.5, totalMoneySaved: 2400, mandatoryHours: 8, electiveHours: 15, publicServiceHours: 2)
    }
    
    public func fetchStudentProfile() -> StudentProfile {
        return StudentProfile(studentId: "661010xxx", name: "Siwakorn P.", faculty: "College of Social Communication Innovation", major: "Interactive and Multimedia Design")
    }
}
