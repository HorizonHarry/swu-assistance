import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @AppStorage("appTheme") private var appTheme: Bool = false
    
    var body: some View {
        ZStack {
            if authViewModel.isAuthenticated {
                Group {
                    if authViewModel.userRole == .professor {
                        ProfessorNavigationIsland()
                            .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.95)), removal: .opacity))
                    } else {
                        MainNavigationIsland()
                            .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.95)), removal: .opacity))
                    }
                }
                    .onAppear {
                        Task {
                            let center = UNUserNotificationCenter.current()
                            let settings = await center.notificationSettings()
                            if settings.authorizationStatus == .notDetermined {
                                _ = await NotificationScheduler.shared.requestAuthorization()
                            }
                        }
                    }
            } else {
                LoginView()
                    .transition(.move(edge: .bottom))
            }
        }
        .environmentObject(authViewModel)
        .preferredColorScheme(appTheme ? .dark : .light)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: authViewModel.isAuthenticated)
        .withToastOverlay()
    }
}

#Preview {
    ContentView()
}
