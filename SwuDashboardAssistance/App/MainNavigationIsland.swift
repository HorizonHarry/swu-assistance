import SwiftUI

public enum AppTab: String, CaseIterable {
    case dashboard = "house.fill"
    case spaces = "building.2.crop.circle.fill"
    case opportunities = "star.fill"
    case identity = "person.text.rectangle.fill"
}

public struct MainNavigationIsland: View {
    @State private var selectedTab: AppTab = .dashboard
    @Namespace private var namespace
    
    public init() {}
    
    public var body: some View {
        ZStack(alignment: .bottom) {
            // Screen Router Area
            Group {
                switch selectedTab {
                case .dashboard:
                    DashboardView()
                case .spaces:
                    SpacesView()
                case .opportunities:
                    OpportunitiesView()
                case .identity:
                    IdentityView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Pre-calculate spacing for floating island
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 90)
            }
            
            // Floating Island Dock
            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            selectedTab = tab
                        }
                    }) {
                        VStack(spacing: 6) {
                            Image(systemName: tab.rawValue)
                                .font(.system(size: 22))
                                .foregroundColor(selectedTab == tab ? SWUTheme.Colors.primaryForeground : SWUTheme.Colors.mutedForeground)
                            
                            if selectedTab == tab {
                                Circle()
                                    .fill(SWUTheme.Colors.primaryForeground)
                                    .frame(width: 4, height: 4)
                            } else {
                                Circle()
                                    .fill(Color.clear)
                                    .frame(width: 4, height: 4)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            ZStack {
                                if selectedTab == tab {
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(SWUTheme.Colors.primary)
                                        .matchedGeometryEffect(id: "activeTab", in: namespace)
                                }
                            }
                        )
                    }
                }
            }
            .padding(10)
            .background(.thinMaterial)
            .cornerRadius(28)
            .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 10)
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
        }
        .onReceive(NotificationCenter.default.publisher(for: .swuDeepLink)) { notification in
            if let userInfo = notification.userInfo, let kind = userInfo["kind"] as? String {
                if kind == "booking" {
                    selectedTab = .identity
                } else if kind == "class" {
                    selectedTab = .dashboard
                }
            }
        }
    }
}

#Preview {
    MainNavigationIsland()
        .environmentObject(AuthViewModel())
}
