import Foundation

public struct Announcement: Identifiable, Codable, Equatable {
    public let id: UUID
    public let title: String
    public let message: String
    public let date: Date
    public let link: URL?
    
    public init(id: UUID = UUID(), title: String, message: String, date: Date = Date(), link: URL? = nil) {
        self.id = id
        self.title = title
        self.message = message
        self.date = date
        self.link = link
    }
}
