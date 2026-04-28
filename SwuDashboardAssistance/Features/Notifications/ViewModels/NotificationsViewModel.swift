import SwiftUI
import Combine

@MainActor
public class NotificationsViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol

    @Published public var notifications: [AppNotification] = []
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String? = nil

    public var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }

    public func fetchNotifications() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            notifications = try await dataService.fetchNotifications()
                .sorted { $0.createdAt > $1.createdAt }
        } catch let error as SWUAPIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func markRead(_ notification: AppNotification) async {
        guard !notification.isRead else { return }
        do {
            try await dataService.markNotificationRead(id: notification.id)
            if let idx = notifications.firstIndex(where: { $0.id == notification.id }) {
                notifications[idx].isRead = true
            }
        } catch {
            // silent fail for mark-read
        }
    }

    public func markAllRead() async {
        for n in notifications where !n.isRead {
            await markRead(n)
        }
    }
}
