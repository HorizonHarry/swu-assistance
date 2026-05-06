import Foundation
import Supabase

public class SupabaseDataService: SWUDataServiceProtocol {
    public init() {}
    
    public func fetchFacilities(page: Int, pageSize: Int, filter: String?) async throws -> [Facility] {
        // Fallback to mock for now
        return try await MockDataStore().fetchFacilities(page: page, pageSize: pageSize, filter: filter)
    }
    
    public func fetchOpportunities(page: Int, pageSize: Int) async throws -> [Opportunity] {
        return try await MockDataStore().fetchOpportunities(page: page, pageSize: pageSize)
    }
    
    public func fetchUserStat(faculty: String) async throws -> UserStat {
        // Here we can fetch real stats from Supabase
        // For now, let's just implement attendance count
        let stat = try await MockDataStore().fetchUserStat(faculty: faculty)
        return stat
    }
    
    public func fetchStudentProfile(studentId: String) async throws -> StudentProfile {
        let response: [DBProfileDetailed] = try await supabase
            .from("profiles")
            .select("*")
            .eq("student_id", value: studentId)
            .execute()
            .value
        
        if let p = response.first {
            return StudentProfile(
                studentId: p.student_id,
                name: p.full_name,
                faculty: p.faculty,
                major: p.department ?? "N/A"
            )
        }
        
        throw SWUAPIError.notFound
    }
    
    public func fetchDailySchedule(faculty: String) async throws -> [DailyScheduleItem] {
        return try await MockDataStore().fetchDailySchedule(faculty: faculty)
    }
    
    public func bookFacility(id: UUID, slot: BookingSlot) async throws -> Booking {
        return try await MockDataStore().bookFacility(id: id, slot: slot)
    }
    
    public func cancelBooking(id: UUID) async throws {
        try await MockDataStore().cancelBooking(id: id)
    }
    
    public func fetchMyBookings() async throws -> [Booking] {
        return try await MockDataStore().fetchMyBookings()
    }
    
    public func applyToOpportunity(id: UUID) async throws -> ApplicationStatus {
        return try await MockDataStore().applyToOpportunity(id: id)
    }
    
    public func fetchMyApplications() async throws -> [Application] {
        return try await MockDataStore().fetchMyApplications()
    }
    
    public func toggleFavoriteOpportunity(id: UUID) async throws -> Bool {
        return try await MockDataStore().toggleFavoriteOpportunity(id: id)
    }
    
    public func fetchFavorites() async throws -> [Opportunity] {
        return try await MockDataStore().fetchFavorites()
    }
    
    public func fetchNotifications() async throws -> [AppNotification] {
        return try await MockDataStore().fetchNotifications()
    }
    
    public func markNotificationRead(id: UUID) async throws {
        try await MockDataStore().markNotificationRead(id: id)
    }
    
    public func fetchAnnouncements() async throws -> [Announcement] {
        return try await MockDataStore().fetchAnnouncements()
    }
}
