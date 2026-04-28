import Foundation

public struct BookingSlot: Codable, Equatable, Hashable {
    public let startTime: Date
    public let endTime: Date
    
    public init(startTime: Date, endTime: Date) {
        self.startTime = startTime
        self.endTime = endTime
    }
}

public struct Booking: Identifiable, Codable, Equatable {
    public let id: UUID
    public let facilityId: UUID
    public let facilityName: String
    public let slot: BookingSlot
    public let status: BookingStatus
    
    public enum BookingStatus: String, Codable, Equatable {
        case upcoming
        case completed
        case cancelled
    }
    
    public init(id: UUID = UUID(), facilityId: UUID, facilityName: String, slot: BookingSlot, status: BookingStatus = .upcoming) {
        self.id = id
        self.facilityId = facilityId
        self.facilityName = facilityName
        self.slot = slot
        self.status = status
    }
}
