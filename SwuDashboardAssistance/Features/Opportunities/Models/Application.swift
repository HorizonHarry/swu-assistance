import Foundation

public enum ApplicationStatus: String, Codable, Equatable {
    case pending = "Pending"
    case accepted = "Accepted"
    case rejected = "Rejected"
}

public struct Application: Identifiable, Codable, Equatable {
    public let id: UUID
    public let opportunityId: UUID
    public let opportunityTitle: String
    public let appliedDate: Date
    public let status: ApplicationStatus
    
    public init(id: UUID = UUID(), opportunityId: UUID, opportunityTitle: String, appliedDate: Date = Date(), status: ApplicationStatus = .pending) {
        self.id = id
        self.opportunityId = opportunityId
        self.opportunityTitle = opportunityTitle
        self.appliedDate = appliedDate
        self.status = status
    }
}
