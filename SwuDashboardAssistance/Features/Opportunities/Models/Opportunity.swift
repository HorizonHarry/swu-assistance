import Foundation

public struct Opportunity: Identifiable, Codable {
    public let id: UUID
    public let title: String
    public let subtitle: String
    public let type: String
    public let tags: [String]
    public let deadline: Date?
    public let requiredGPA: Double?
    
    public init(id: UUID = UUID(), title: String, subtitle: String, type: String, tags: [String], deadline: Date? = nil, requiredGPA: Double? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.type = type
        self.tags = tags
        self.deadline = deadline
        self.requiredGPA = requiredGPA
    }
}
