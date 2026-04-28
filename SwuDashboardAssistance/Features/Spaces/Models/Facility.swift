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
    public var isBookable: Bool
    public var latitude: Double
    public var longitude: Double
    
    public init(id: UUID = UUID(), name: String, campus: String, category: String, description: String, location: String, density: Int = 0, isFree: Bool = true, isBookable: Bool = false, latitude: Double = 0.0, longitude: Double = 0.0) {
        self.id = id
        self.name = name
        self.campus = campus
        self.category = category
        self.description = description
        self.location = location
        self.density = density
        self.isFree = isFree
        self.isBookable = isBookable
        self.latitude = latitude
        self.longitude = longitude
    }
}
