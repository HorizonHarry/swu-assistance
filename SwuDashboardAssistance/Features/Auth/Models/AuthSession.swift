import Foundation

public struct AuthSession: Codable, Equatable {
    public let accessToken: String
    public let refreshToken: String
    public let expiresAt: Date
    public let studentId: String
    
    public init(accessToken: String, refreshToken: String, expiresAt: Date, studentId: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
        self.studentId = studentId
    }
    
    public var isValid: Bool {
        return Date() < expiresAt
    }
    
    public var needsRefresh: Bool {
        // Should refresh if expiring within 5 minutes (300 seconds)
        return Date().addingTimeInterval(300) >= expiresAt
    }
}
