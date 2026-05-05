import Foundation

public struct AuthSession: Codable, Equatable {
    public let accessToken: String
    public let refreshToken: String
    public let expiresAt: Date
    public let userId: String
    public let role: UserRole
    
    public init(accessToken: String, refreshToken: String, expiresAt: Date, userId: String, role: UserRole) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
        self.userId = userId
        self.role = role
    }
    
    public var isValid: Bool {
        return Date() < expiresAt
    }
    
    public var needsRefresh: Bool {
        // Should refresh if expiring within 5 minutes (300 seconds)
        return Date().addingTimeInterval(300) >= expiresAt
    }
}
