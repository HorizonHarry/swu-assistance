import SwiftUI
import Combine

public enum SpacesSortOption: String, CaseIterable, Identifiable {
    case densityAsc = "ว่างที่สุด"
    case densityDesc = "คนเยอะที่สุด"
    case nameAsc = "ชื่อ A-Z"
    public var id: String { rawValue }
}

@MainActor
public class SpacesViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol

    @Published public var allFacilities: [Facility] = []
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String? = nil
    @Published public var bookingInProgress: Bool = false
    @Published public var lastBookingMessage: String? = nil

    @Published public var searchText: String = ""
    @Published public var selectedCampus: String? = nil
    @Published public var selectedCategory: String? = nil
    @Published public var sortOption: SpacesSortOption = .densityAsc
    @Published public var showOnlyBookable: Bool = false

    public var availableCampuses: [String] {
        Array(Set(allFacilities.map { $0.campus })).sorted()
    }

    public var availableCategories: [String] {
        Array(Set(allFacilities.map { $0.category })).sorted()
    }

    public var facilities: [Facility] {
        var result = allFacilities

        if let campus = selectedCampus {
            result = result.filter { $0.campus == campus }
        }
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        if showOnlyBookable {
            result = result.filter { $0.isBookable }
        }
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        if !q.isEmpty {
            result = result.filter {
                $0.name.lowercased().contains(q) ||
                $0.description.lowercased().contains(q) ||
                $0.location.lowercased().contains(q)
            }
        }

        switch sortOption {
        case .densityAsc: result.sort { $0.density < $1.density }
        case .densityDesc: result.sort { $0.density > $1.density }
        case .nameAsc: result.sort { $0.name < $1.name }
        }
        return result
    }

    public var activeFilterCount: Int {
        var n = 0
        if selectedCampus != nil { n += 1 }
        if selectedCategory != nil { n += 1 }
        if showOnlyBookable { n += 1 }
        return n
    }

    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }

    public func fetchFacilities() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            allFacilities = try await dataService.fetchFacilities(page: 1, pageSize: 50, filter: nil)
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func bookFacility(_ facility: Facility, slot: BookingSlot) async -> Booking? {
        bookingInProgress = true
        lastBookingMessage = nil
        defer { bookingInProgress = false }
        do {
            let booking = try await dataService.bookFacility(id: facility.id, slot: slot)
            lastBookingMessage = "จอง \(facility.name) สำเร็จ"
            ToastCenter.shared.success("จองห้องสำเร็จ", subtitle: facility.name)
            await NotificationScheduler.shared.scheduleBookingReminder(booking: booking)
            return booking
        } catch let error as SWUAPIError {
            lastBookingMessage = error.errorDescription
            ToastCenter.shared.error("จองไม่สำเร็จ", subtitle: error.errorDescription)
            return nil
        } catch {
            lastBookingMessage = error.localizedDescription
            ToastCenter.shared.error("จองไม่สำเร็จ", subtitle: error.localizedDescription)
            return nil
        }
    }

    public func resetFilters() {
        selectedCampus = nil
        selectedCategory = nil
        showOnlyBookable = false
        sortOption = .densityAsc
    }
}
