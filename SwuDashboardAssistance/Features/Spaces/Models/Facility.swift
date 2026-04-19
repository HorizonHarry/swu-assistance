import Foundation

public struct Facility: Identifiable, Codable {
    public let id: UUID
    public let name: String
    public let campus: String
    public let category: String
    public let description: String
    public let location: String
    public var density: Int // For mocked real-time status 0-100%
    public var isFree: Bool
    
    public init(id: UUID = UUID(), name: String, campus: String, category: String, description: String, location: String, density: Int = 0, isFree: Bool = true) {
        self.id = id
        self.name = name
        self.campus = campus
        self.category = category
        self.description = description
        self.location = location
        self.density = density
        self.isFree = isFree
    }
}
