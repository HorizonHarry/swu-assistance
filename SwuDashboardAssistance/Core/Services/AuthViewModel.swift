import SwiftUI
import Combine

@MainActor
public class AuthViewModel: ObservableObject {
    @Published public var isAuthenticated: Bool = false
    @Published public var isAuthenticating: Bool = false
    @Published public var errorMessage: String? = nil
    @Published public var currentStudent: StudentProfile? = nil
    @Published public var currentProfessor: ProfessorProfile? = nil
    @Published public var userRole: UserRole = .student
    
    // Preferences
    @AppStorage("isBiometricEnabled") public var isBiometricEnabled: Bool = false
    @AppStorage("isRememberMeEnabled") public var isRememberMeEnabled: Bool = false
    
    private let authService: AuthServiceProtocol
    private let studentRepository = StudentRepository()
    private let professorRepository = ProfessorRepository()
    
    public init(authService: AuthServiceProtocol = MockAuthService()) {
        self.authService = authService
        checkSession()
    }
    
    public func checkSession() {
        if let session = KeychainStore.shared.readSession(), session.isValid {
            // Restore session
            Task {
                if session.role == .professor {
                    if let user = try? await professorRepository.findProfessor(by: session.userId) {
                        await MainActor.run {
                            self.currentProfessor = user.profile
                            self.userRole = .professor
                            self.isAuthenticated = true
                        }
                    }
                } else {
                    if let user = try? await studentRepository.findStudent(by: session.userId) {
                        await MainActor.run {
                            self.currentStudent = user.profile
                            self.userRole = .student
                            self.isAuthenticated = true
                        }
                    }
                }
            }
        } else {
            // Check if Biometric is enabled and we have a remembered ID
            if isBiometricEnabled {
                Task {
                    await authenticateWithBiometrics()
                }
            }
        }
    }
    
    public func login(buaSriId: String, pass: String) async {
        self.isAuthenticating = true
        self.errorMessage = nil
        
        do {
            let session = try await authService.login(buaSriId: buaSriId, password: pass)
            
            if isRememberMeEnabled {
                _ = KeychainStore.shared.saveSession(session)
            }
            
            if session.role == .professor {
                if let user = try? await professorRepository.findProfessor(by: session.userId) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        self.currentProfessor = user.profile
                        self.userRole = .professor
                        self.isAuthenticated = true
                    }
                }
            } else {
                if let user = try? await studentRepository.findStudent(by: session.userId) {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        self.currentStudent = user.profile
                        self.userRole = .student
                        self.isAuthenticated = true
                    }
                }
            }

        } catch let error as SWUAPIError {
            withAnimation {
                self.errorMessage = error.errorDescription
            }
        } catch {
            withAnimation {
                self.errorMessage = error.localizedDescription
            }
        }
        
        self.isAuthenticating = false
    }
    
    public func authenticateWithBiometrics() async {
        do {
            let success = try await BiometricService.shared.authenticate()
            if success {
                // In a real app, you would retrieve the stored credentials from Keychain and log them in
                // Here we just mock a successful login for a default user if biometrics succeed
                // We'll use the last session's studentId if available, or fallback
                let fallbackId = "co661010195"
                let pass = "12345"
                await login(buaSriId: fallbackId, pass: pass)
            }
        } catch {
            withAnimation {
                self.errorMessage = "ไม่สามารถยืนยันตัวตนด้วย Biometrics ได้: \(error.localizedDescription)"
            }
        }
    }
    
    public func logout() async {
        do {
            try await authService.logout()
            KeychainStore.shared.clearSession()
            
            withAnimation(.spring()) {
                self.isAuthenticated = false
                self.currentStudent = nil
                self.currentProfessor = nil
            }
        } catch {
            self.errorMessage = "Logout failed: \(error.localizedDescription)"
        }
    }
}
