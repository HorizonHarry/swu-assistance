import SwiftUI
import Combine
import Supabase

@MainActor
public class IdentityViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol

    @Published public var myBookings: [Booking] = []
    @Published public var myApplications: [Application] = []
    @Published public var favoriteOpportunities: [Opportunity] = []
    @Published public var myAttendance: [AttendanceRecord] = []

    @Published public var isLoadingBookings: Bool = false
    @Published public var isLoadingApplications: Bool = false
    @Published public var isLoadingFavorites: Bool = false
    @Published public var isLoadingAttendance: Bool = false
    @Published public var errorMessage: String? = nil

    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }

    public func loadAll(studentId: String? = nil) async {
        async let bookings: Void = fetchMyBookings()
        async let applications: Void = fetchMyApplications()
        async let favorites: Void = fetchFavorites()
        async let attendance: Void = fetchMyAttendance(studentId: studentId)
        _ = await (bookings, applications, favorites, attendance)
    }

    public func fetchMyAttendance(studentId: String?) async {
        guard let studentId = studentId else { return }
        isLoadingAttendance = true
        defer { isLoadingAttendance = false }
        
        do {
            // First get the UUID from profiles
            let profiles: [DBProfileId] = try await supabase
                .from("profiles")
                .select("id")
                .eq("student_id", value: studentId)
                .execute()
                .value
            
            guard let studentUUID = profiles.first?.id else { return }
            
            // Fetch records from attendance_records joined with courses
            // Note: Since DBCourse with joined select is complex, we just fetch records and then map
            let response: [DBAttendanceRecordWithProfile] = try await supabase
                .from("attendance_records")
                .select("*, courses(*)") // We need course info
                .eq("student_id", value: studentUUID.uuidString)
                .order("check_in_time", ascending: false)
                .execute()
                .value
            
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            
            self.myAttendance = response.compactMap { item in
                // Parsing logic...
                let timestamp = formatter.date(from: item.check_in_time) ?? Date()
                
                // We need the course name which is in the joined data
                // For simplicity, let's assume we can get it or just use course_id
                return AttendanceRecord(
                    id: item.id.uuidString,
                    courseSessionId: item.course_id.uuidString,
                    studentId: studentId,
                    studentName: "", // Student already knows their name
                    timestamp: timestamp
                )
            }
        } catch {
            print("Error fetching attendance: \(error)")
        }
    }

    public func fetchMyBookings() async {
        isLoadingBookings = true
        defer { isLoadingBookings = false }
        do {
            myBookings = try await dataService.fetchMyBookings()
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func cancelBooking(_ booking: Booking) async {
        do {
            try await dataService.cancelBooking(id: booking.id)
            myBookings.removeAll { $0.id == booking.id }
            ToastCenter.shared.info("ยกเลิกการจองแล้ว", subtitle: booking.facilityName)
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
            ToastCenter.shared.error("ยกเลิกไม่สำเร็จ", subtitle: error.errorDescription)
        } catch {
            errorMessage = error.localizedDescription
            ToastCenter.shared.error("ยกเลิกไม่สำเร็จ", subtitle: error.localizedDescription)
        }
    }

    public func fetchMyApplications() async {
        isLoadingApplications = true
        defer { isLoadingApplications = false }
        do {
            myApplications = try await dataService.fetchMyApplications()
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func fetchFavorites() async {
        isLoadingFavorites = true
        defer { isLoadingFavorites = false }
        do {
            favoriteOpportunities = try await dataService.fetchFavorites()
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
