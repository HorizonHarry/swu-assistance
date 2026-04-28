import SwiftUI

public struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var buaSriId: String = ""
    @State private var password: String = ""
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // App Logo or Title
            VStack(spacing: 8) {
                Image(systemName: "graduationcap.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(SWUTheme.Colors.primary)
                    .shadow(color: SWUTheme.Colors.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                
                Text("SWU Connect")
                    .font(.system(.title, design: .default).weight(.bold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Text("Value Extractor for COSCI")
                    .font(.subheadline)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            .padding(.bottom, 20)
            
            // Input Fields
            VStack(spacing: 16) {
                TextField("BuaSri ID (e.g. co661010195)", text: $buaSriId)
                    .padding()
                    .background(SWUTheme.Colors.card)
                    .cornerRadius(SWUTheme.Layout.radius)
                    .overlay(
                        RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                            .stroke(SWUTheme.Colors.border, lineWidth: 1)
                    )
                    .textInputAutocapitalization(.never)
                
                SecureField("Password", text: $password)
                    .padding()
                    .background(SWUTheme.Colors.card)
                    .cornerRadius(SWUTheme.Layout.radius)
                    .overlay(
                        RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                            .stroke(SWUTheme.Colors.border, lineWidth: 1)
                    )
            }
            .padding(.horizontal, 30)
            
            // Preferences
            HStack {
                Toggle(isOn: $authViewModel.isRememberMeEnabled) {
                    Text("จดจำฉันในครั้งต่อไป")
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.foreground)
                }
                .toggleStyle(SwitchToggleStyle(tint: SWUTheme.Colors.primary))
            }
            .padding(.horizontal, 30)
            
            // Error Message
            if let error = authViewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .transition(.opacity)
            }
            
            // Login Button & Biometrics
            HStack(spacing: 12) {
                Button(action: {
                    Task {
                        await authViewModel.login(buaSriId: buaSriId, pass: password)
                    }
                }) {
                    HStack {
                        if authViewModel.isAuthenticating {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .padding(.trailing, 5)
                        }
                        Text("เข้าสู่ระบบ")
                            .font(.system(.body, design: .default).weight(.bold))
                    }
                    .foregroundColor(SWUTheme.Colors.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(buaSriId.isEmpty || password.isEmpty || authViewModel.isAuthenticating ? SWUTheme.Colors.mutedForeground : SWUTheme.Colors.primary)
                    .cornerRadius(SWUTheme.Layout.radius)
                    .shadow(color: SWUTheme.Colors.primary.opacity(buaSriId.isEmpty || password.isEmpty ? 0 : 0.3), radius: 8, x: 0, y: 4)
                }
                .disabled(buaSriId.isEmpty || password.isEmpty || authViewModel.isAuthenticating)
                
                if authViewModel.isBiometricEnabled {
                    Button(action: {
                        Task {
                            await authViewModel.authenticateWithBiometrics()
                        }
                    }) {
                        Image(systemName: "faceid")
                            .font(.system(size: 24))
                            .foregroundColor(SWUTheme.Colors.primary)
                            .frame(width: 56, height: 56)
                            .background(SWUTheme.Colors.card)
                            .cornerRadius(SWUTheme.Layout.radius)
                            .overlay(
                                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
                            )
                    }
                }
            }
            .padding(.horizontal, 30)
            .padding(.top, 10)
            
            Spacer()
        }
        .withAmbientBackground()
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
