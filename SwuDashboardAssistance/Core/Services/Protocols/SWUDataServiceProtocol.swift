import Foundation

public protocol SWUDataServiceProtocol {
    func fetchFacilities() -> [Facility]
    func fetchOpportunities() -> [Opportunity]
    func fetchUserStat() -> UserStat
    func fetchStudentProfile() -> StudentProfile
    
    // Additional domain-specific methods can be added here
    // e.g., func bookRoom(id: UUID, timeSlot: String) -> Bool
}
