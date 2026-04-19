import SwiftUI
import Combine

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isAuthenticating: Bool = false
    @Published var errorMessage: String? = nil
    
    // Mock credentials
    private let mockUsername = "co661010195"
    private let mockPassword = "12345"
    
    public init() {}
    
    public func login(buaSriId: String, pass: String) {
        self.isAuthenticating = true
        self.errorMessage = nil
        
        // Mock network delay (2 seconds)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if buaSriId.lowercased() == self.mockUsername && pass == self.mockPassword {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    self.isAuthenticated = true
                }
            } else {
                withAnimation {
                    self.errorMessage = "รหัสบัวศรี หรือ รหัสผ่านไม่ถูกต้อง"
                }
            }
            self.isAuthenticating = false
        }
    }
    
    public func logout() {
        withAnimation(.spring()) {
            self.isAuthenticated = false
        }
    }
}
