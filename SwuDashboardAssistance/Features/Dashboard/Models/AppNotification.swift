import Foundation

public enum NotificationCategory: String, Codable, Equatable {
    case booking
    case opportunity
    case announcement
    case system
}

public struct AppNotification: Identifiable, Codable, Equatable {
    public let id: UUID
    public let title: String
    public let body: String
    public let category: NotificationCategory
    public let createdAt: Date
    public var isRead: Bool
    
    public init(id: UUID = UUID(), title: String, body: String, category: NotificationCategory, createdAt: Date = Date(), isRead: Bool = false) {
        self.id = id
        self.title = title
        self.body = body
        self.category = category
        self.createdAt = createdAt
        self.isRead = isRead
    }
}
