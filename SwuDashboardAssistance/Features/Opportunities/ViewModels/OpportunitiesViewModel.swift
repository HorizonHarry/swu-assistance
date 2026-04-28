import SwiftUI
import Combine

public enum OpportunitiesSortOption: String, CaseIterable, Identifiable {
    case deadlineAsc = "ใกล้หมดเขต"
    case titleAsc = "ชื่อ A-Z"
    public var id: String { rawValue }
}

@MainActor
public class OpportunitiesViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol

    @Published public var allOpportunities: [Opportunity] = []
    @Published public var favoriteIDs: Set<UUID> = []
    @Published public var appliedIDs: Set<UUID> = []
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String? = nil
    @Published public var lastActionMessage: String? = nil
    @Published public var actionInProgress: Bool = false

    @Published public var searchText: String = ""
    @Published public var selectedType: String? = nil
    @Published public var showOnlyFavorites: Bool = false
    @Published public var sortOption: OpportunitiesSortOption = .deadlineAsc

    public var availableTypes: [String] {
        Array(Set(allOpportunities.map { $0.type })).sorted()
    }

    public var opportunities: [Opportunity] {
        var result = allOpportunities

        if let type = selectedType {
            result = result.filter { $0.type == type }
        }
        if showOnlyFavorites {
            result = result.filter { favoriteIDs.contains($0.id) }
        }
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        if !q.isEmpty {
            result = result.filter {
                $0.title.lowercased().contains(q) ||
                $0.subtitle.lowercased().contains(q) ||
                $0.tags.joined(separator: " ").lowercased().contains(q)
            }
        }

        switch sortOption {
        case .deadlineAsc:
            result.sort { (a, b) in
                (a.deadline ?? .distantFuture) < (b.deadline ?? .distantFuture)
            }
        case .titleAsc:
            result.sort { $0.title < $1.title }
        }
        return result
    }

    public var activeFilterCount: Int {
        var n = 0
        if selectedType != nil { n += 1 }
        if showOnlyFavorites { n += 1 }
        return n
    }

    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }

    public func fetchOpportunities() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            allOpportunities = try await dataService.fetchOpportunities(page: 1, pageSize: 50)
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func toggleFavorite(_ opportunity: Opportunity) async {
        do {
            let isNowFavorite = try await dataService.toggleFavoriteOpportunity(id: opportunity.id)
            if isNowFavorite {
                favoriteIDs.insert(opportunity.id)
                if let deadline = opportunity.deadline {
                    await NotificationScheduler.shared.scheduleOpportunityReminder(opportunityTitle: opportunity.title, deadline: deadline)
                }
            } else {
                favoriteIDs.remove(opportunity.id)
            }
        } catch let error as SWUAPIError {
            lastActionMessage = error.errorDescription
        } catch {
            lastActionMessage = error.localizedDescription
        }
    }

    public func apply(_ opportunity: Opportunity) async -> Bool {
        actionInProgress = true
        lastActionMessage = nil
        defer { actionInProgress = false }
        do {
            _ = try await dataService.applyToOpportunity(id: opportunity.id)
            appliedIDs.insert(opportunity.id)
            lastActionMessage = "สมัคร \"\(opportunity.title)\" สำเร็จ"
            ToastCenter.shared.success("ส่งใบสมัครแล้ว", subtitle: opportunity.title)
            return true
        } catch let error as SWUAPIError {
            lastActionMessage = error.errorDescription
            ToastCenter.shared.error("สมัครไม่สำเร็จ", subtitle: error.errorDescription)
            return false
        } catch {
            lastActionMessage = error.localizedDescription
            ToastCenter.shared.error("สมัครไม่สำเร็จ", subtitle: error.localizedDescription)
            return false
        }
    }

    public func isFavorite(_ opportunity: Opportunity) -> Bool {
        favoriteIDs.contains(opportunity.id)
    }

    public func hasApplied(_ opportunity: Opportunity) -> Bool {
        appliedIDs.contains(opportunity.id)
    }

    public func resetFilters() {
        selectedType = nil
        showOnlyFavorites = false
        sortOption = .deadlineAsc
    }
}
