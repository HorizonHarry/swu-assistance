import Foundation
import LocalAuthentication

public protocol AuthServiceProtocol {
    func login(buaSriId: String, password: String) async throws -> AuthSession
    func refresh(session: AuthSession) async throws -> AuthSession
    func logout() async throws
}

public class MockAuthService: AuthServiceProtocol {
    private let studentRepository = StudentRepository()
    private let professorRepository = ProfessorRepository()
    
    public init() {}
    
    public func login(buaSriId: String, password: String) async throws -> AuthSession {
        // Regex validate basic pattern ^(co|ip|sc|ba|hm|en|me)\d{9}$ or pf\d{9}
        let isProfessor = buaSriId.lowercased().hasPrefix("pf")
        
        if !isProfessor {
            let pattern = "^(co|ip|sc|ba|hm|en|me)\\d{9}$"
            let range = NSRange(location: 0, length: buaSriId.utf16.count)
            let regex = try! NSRegularExpression(pattern: pattern, options: .caseInsensitive)
            
            if regex.firstMatch(in: buaSriId, options: [], range: range) == nil {
                throw SWUAPIError.unknown("รูปแบบรหัสนิสิตไม่ถูกต้อง")
            }
        }
        
        // Network delay
        try await Task.sleep(nanoseconds: 800_000_000)
        
        // Verify via repository
        if isProfessor {
            if let user = try? await professorRepository.findProfessor(by: buaSriId), user.password == password {
                let session = AuthSession(
                    accessToken: "mock_access_token_\(UUID().uuidString)",
                    refreshToken: "mock_refresh_token_\(UUID().uuidString)",
                    expiresAt: Date().addingTimeInterval(3600), // 1 hour
                    userId: buaSriId,
                    role: .professor
                )
                return session
            } else {
                throw SWUAPIError.unauthorized
            }
        } else {
            if let user = try? await studentRepository.findStudent(by: buaSriId), user.password == password {
                let session = AuthSession(
                    accessToken: "mock_access_token_\(UUID().uuidString)",
                    refreshToken: "mock_refresh_token_\(UUID().uuidString)",
                    expiresAt: Date().addingTimeInterval(3600), // 1 hour
                    userId: buaSriId,
                    role: .student
                )
                return session
            } else {
                throw SWUAPIError.unauthorized
            }
        }
    }
    
    public func refresh(session: AuthSession) async throws -> AuthSession {
        try await Task.sleep(nanoseconds: 500_000_000)
        
        let newSession = AuthSession(
            accessToken: "mock_access_token_\(UUID().uuidString)",
            refreshToken: session.refreshToken,
            expiresAt: Date().addingTimeInterval(3600),
            userId: session.userId,
            role: session.role
        )
        return newSession
    }
    
    public func logout() async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        // Does nothing in mock, AuthViewModel will clear Keychain
    }
}

public class BiometricService {
    public static let shared = BiometricService()
    
    private init() {}
    
    public func authenticate() async throws -> Bool {
        let context = LAContext()
        var error: NSError?
        
        // Check if authentication is possible
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "เข้าสู่ระบบ SWU Connect ด้วย Biometrics"
            do {
                let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
                return success
            } catch {
                throw error
            }
        } else {
            if let err = error {
                throw err
            }
            return false
        }
    }
}
