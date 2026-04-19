import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            if authViewModel.isAuthenticated {
                MainNavigationIsland()
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.95)), removal: .opacity))
            } else {
                LoginView()
                    .transition(.move(edge: .bottom))
            }
        }
        .environmentObject(authViewModel)
        .preferredColorScheme(.light) // Keeping light mode for ambient red background styling
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: authViewModel.isAuthenticated)
    }
}

#Preview {
    ContentView()
}
