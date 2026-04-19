import SwiftUI

public struct IdentityView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    public init() {}
    public var body: some View {
        VStack(spacing: 20) {
            Text("Digital Identity")
                .font(.largeTitle.bold())
                .foregroundColor(SWUTheme.Colors.foreground)
            
            Spacer()
            
            Button("Log Out") {
                authViewModel.logout()
            }
            .foregroundColor(.red)
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .withAmbientBackground()
    }
}

#Preview {
    IdentityView()
        .environmentObject(AuthViewModel())
}
