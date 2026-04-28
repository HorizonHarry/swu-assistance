import SwiftUI
import Combine

@MainActor
public class IdentityViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol

    @Published public var myBookings: [Booking] = []
    @Published public var myApplications: [Application] = []
    @Published public var favoriteOpportunities: [Opportunity] = []

    @Published public var isLoadingBookings: Bool = false
    @Published public var isLoadingApplications: Bool = false
    @Published public var isLoadingFavorites: Bool = false
    @Published public var errorMessage: String? = nil

    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }

    public func loadAll() async {
        async let bookings: Void = fetchMyBookings()
        async let applications: Void = fetchMyApplications()
        async let favorites: Void = fetchFavorites()
        _ = await (bookings, applications, favorites)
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
