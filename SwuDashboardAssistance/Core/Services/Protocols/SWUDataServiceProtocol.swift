import Foundation

public protocol SWUDataServiceProtocol {
    // Existing (updated to async throws)
    func fetchFacilities(page: Int, pageSize: Int, filter: String?) async throws -> [Facility]
    func fetchOpportunities(page: Int, pageSize: Int) async throws -> [Opportunity]
    func fetchUserStat(faculty: String) async throws -> UserStat
    func fetchStudentProfile(studentId: String) async throws -> StudentProfile
    func fetchDailySchedule(faculty: String) async throws -> [DailyScheduleItem]
    
    // Spaces / Bookings
    func bookFacility(id: UUID, slot: BookingSlot) async throws -> Booking
    func cancelBooking(id: UUID) async throws
    func fetchMyBookings() async throws -> [Booking]
    
    // Opportunities
    func applyToOpportunity(id: UUID) async throws -> ApplicationStatus
    func fetchMyApplications() async throws -> [Application]
    func toggleFavoriteOpportunity(id: UUID) async throws -> Bool
    func fetchFavorites() async throws -> [Opportunity]
    
    // Notifications & Announcements
    func fetchNotifications() async throws -> [AppNotification]
    func markNotificationRead(id: UUID) async throws
    func fetchAnnouncements() async throws -> [Announcement]
}
