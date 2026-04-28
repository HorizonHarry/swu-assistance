import SwiftUI

public struct DashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = DashboardViewModel()
    
    @State private var showingEditor = false
    @State private var editMode: EditMode = .inactive
    @State private var showNotifications = false
    @StateObject private var notificationsViewModel = NotificationsViewModel()
    
    @AppStorage("dashboard_visible_cards") private var visibleCardsData: String = "hero,stat,metrics,academic,access,opportunity,schedule"
    @AppStorage("dashboard_card_order") private var cardOrderData: String = "hero,stat,metrics,academic,access,opportunity,schedule"
    
    @State private var visibleCards: Set<String> = []
    @State private var cardOrder: [String] = []

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .padding(.bottom, 16)

                if viewModel.isLoading && viewModel.userStat == nil {
                    VStack(spacing: 12) {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 18)
                                .fill(SWUTheme.Colors.card)
                                .frame(height: 150)
                                .shimmer()
                        }
                    }
                    .padding(.horizontal, 16)
                } else if let error = viewModel.errorMessage, viewModel.userStat == nil {
                    ErrorStateView(error: error) {
                        Task { await viewModel.refresh() }
                    }
                    .padding(.horizontal, 16)
                } else if let stat = viewModel.userStat {
                    VStack(spacing: 12) {
                        // Announcements Carousel
                        if !viewModel.announcements.isEmpty {
                            TabView {
                                ForEach(viewModel.announcements) { announcement in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(announcement.title)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(SWUTheme.Colors.primary)
                                            Text(announcement.message)
                                                .font(.system(size: 12))
                                                .foregroundColor(SWUTheme.Colors.mutedForeground)
                                                .lineLimit(2)
                                        }
                                        Spacer()
                                        Image(systemName: "megaphone.fill")
                                            .foregroundColor(SWUTheme.Colors.primary)
                                            .opacity(0.5)
                                    }
                                    .padding()
                                    .background(SWUTheme.Colors.primary.opacity(0.1))
                                    .cornerRadius(12)
                                    .padding(.horizontal, 4)
                                }
                            }
                            .frame(height: 80)
                            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        }
                        
                        // Bento Grid Header
                        let nextClass = viewModel.schedule.first(where: { item in
                            guard let end = item.endDate else { return true }
                            return end > Date()
                        })
                        bentoHeader(nextClass: nextClass)
                        
                        ForEach(cardOrder, id: \.self) { cardId in
                            if visibleCards.contains(cardId) {
                                cardView(for: cardId, stat: stat)
                                    .onLongPressGesture {
                                        let generator = UIImpactFeedbackGenerator(style: .medium)
                                        generator.impactOccurred()
                                        editMode = .active
                                        showingEditor = true
                                    }
                            }
                        }
                        
                        // Edit Button at the bottom
                        Button(action: { 
                            editMode = .inactive
                            showingEditor = true 
                        }) {
                            HStack {
                                Image(systemName: "slider.horizontal.3")
                                Text("Edit Dashboard")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(SWUTheme.Colors.card.opacity(0.5))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
                            )
                        }
                        .padding(.top, 10)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 110)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .withAmbientBackground()
        .sheet(isPresented: $showingEditor) {
            dashboardEditor
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
        }
        .task {
            loadSettings()
            async let dashboardFetch: Void = viewModel.fetchData(profile: authViewModel.currentStudent)
            async let notificationsFetch: Void = notificationsViewModel.fetchNotifications()
            _ = await (dashboardFetch, notificationsFetch)
        }
        .refreshable {
            async let refresh1: Void = viewModel.refresh()
            async let refresh2: Void = notificationsViewModel.fetchNotifications()
            _ = await (refresh1, refresh2)
        }
        .onChange(of: visibleCards) { _, _ in saveSettings() }
        .onChange(of: cardOrder) { _, _ in saveSettings() }
    }

    private func loadSettings() {
        if visibleCardsData.isEmpty {
            visibleCardsData = "hero,stat,metrics,academic,access,opportunity,schedule"
        }
        if cardOrderData.isEmpty {
            cardOrderData = "hero,stat,metrics,academic,access,opportunity,schedule"
        }
        
        visibleCards = Set(visibleCardsData.split(separator: ",").map(String.init))
        cardOrder = cardOrderData.split(separator: ",").map(String.init)
        
        let allCards = ["hero", "stat", "metrics", "academic", "access", "opportunity", "schedule"]
        for card in allCards {
            if !cardOrder.contains(card) {
                cardOrder.append(card)
            }
        }
    }
    
    private func saveSettings() {
        visibleCardsData = visibleCards.joined(separator: ",")
        cardOrderData = cardOrder.joined(separator: ",")
    }

    @ViewBuilder
    private func cardView(for id: String, stat: UserStat) -> some View {
        switch id {
        case "stat":
            HStack(spacing: 10) {
                // Library Visits / Points
                VStack(alignment: .leading, spacing: 8) {
                    Text("Library Visits")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(SWUTheme.Colors.amber)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(stat.campusAccessData.reduce(0, +))")
                            .font(.system(size: 38, weight: .bold))
                            .tracking(-1.5)
                        Text("ครั้ง")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                            .padding(.bottom, 4)
                        Spacer()
                        Image(systemName: "sparkles")
                            .font(.system(size: 32))
                            .foregroundColor(SWUTheme.Colors.amber)
                            .shadow(color: SWUTheme.Colors.amber.opacity(0.4), radius: 4, y: 2)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right")
                        Text("สะสมแต้มเพื่ออัปเกรด (เร็วๆ นี้)")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(SWUTheme.Colors.amber)
                }
                .padding(16)
                .background(SWUTheme.Colors.card)
                .cornerRadius(18)
                .softShadow()
                .frame(maxWidth: .infinity)
                
                // Activity Rings
                VStack(alignment: .leading, spacing: 8) {
                    Text("Activity")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                    
                    ActivityRingsView(size: 80, values: stat.activityRings)
                        .frame(maxWidth: .infinity)
                }
                .padding(16)
                .background(SWUTheme.Colors.card)
                .cornerRadius(18)
                .softShadow()
                .frame(width: 130)
            }
        case "metrics":
            MetricChipsView(metrics: stat.metrics)
        case "academic":
            AcademicMetricsView(
                gpax: stat.gpax,
                creditsEarned: stat.creditsEarned,
                creditsTotal: stat.creditsTotal
            )
        case "access":
            CampusAccessCalendarView(accessData: stat.campusAccessData)
        case "opportunity":
            if let firstOp = viewModel.carousel.first {
                OpportunityBanner(item: firstOp)
            }
        case "schedule":
            V1ScheduleView(items: viewModel.schedule)
        default:
            EmptyView()
        }
    }

    private var dashboardEditor: some View {
        NavigationView {
            List {
                Section(
                    header: Text("Show/Hide & Reorder Cards"), 
                    footer: Text("Drag the handles on the right to rearrange your dashboard layout. Use the toggles to show or hide specific cards.")
                ) {
                    ForEach(cardOrder, id: \.self) { id in
                        Toggle(cardName(for: id), isOn: toggleBinding(id))
                    }
                    .onMove { source, destination in
                        cardOrder.move(fromOffsets: source, toOffset: destination)
                    }
                }
            }
            .environment(\.editMode, $editMode)
            .navigationTitle("Edit Dashboard")
            .navigationBarItems(
                leading: EditButton(),
                trailing: Button("Done") { showingEditor = false }
            )
        }
    }
    
    private func cardName(for id: String) -> String {
        switch id {
        case "stat": return "Library Streak & Activity"
        case "metrics": return "Faculty Metrics"
        case "academic": return "Academic Performance"
        case "access": return "Weekly Schedule Strip"
        case "opportunity": return "Opportunity Banner"
        case "schedule": return "Daily Schedule"
        default: return id.capitalized
        }
    }
    
    private func toggleBinding(_ id: String) -> Binding<Bool> {
        Binding(
            get: { visibleCards.contains(id) },
            set: { isVisible in
                if isVisible {
                    visibleCards.insert(id)
                } else {
                    visibleCards.remove(id)
                }
            }
        )
    }

    private func bentoHeader(nextClass: DailyScheduleItem?) -> some View {
        HStack(spacing: 12) {
            // Left Bento Box (Date & Summary)
            VStack(alignment: .leading, spacing: 8) {
                Text(dateString)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                
                Text("Today")
                    .font(.system(size: 24, weight: .black))
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Spacer()
                
                HStack {
                    Circle()
                        .fill(viewModel.schedule.isEmpty ? SWUTheme.Colors.emerald : SWUTheme.Colors.primary)
                        .frame(width: 8, height: 8)
                    Text(viewModel.schedule.isEmpty ? "No classes" : "\(viewModel.schedule.count) Classes")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SWUTheme.Colors.card)
            .cornerRadius(24)
            .softShadow()
            
            // Right Bento Box (Next Class or Free Time)
            if let item = nextClass {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Next Up")
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(item.accent.color.opacity(0.15))
                            .foregroundColor(item.accent.color)
                            .clipShape(Capsule())
                        Spacer()
                        Image(systemName: "bell.badge.fill")
                            .foregroundColor(item.accent.color)
                            .font(.system(size: 14))
                    }
                    
                    Spacer()
                    
                    Text(item.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(SWUTheme.Colors.foreground)
                        .lineLimit(2)
                    
                    Text(item.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                        .lineLimit(1)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SWUTheme.Colors.card)
                .cornerRadius(24)
                .softShadow()
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("All Done")
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(SWUTheme.Colors.emerald.opacity(0.15))
                            .foregroundColor(SWUTheme.Colors.emerald)
                            .clipShape(Capsule())
                        Spacer()
                        Image(systemName: "sparkles")
                            .foregroundColor(SWUTheme.Colors.emerald)
                    }
                    
                    Spacer()
                    
                    Text("Free Time")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(SWUTheme.Colors.foreground)
                    
                    Text("พักผ่อนได้เต็มที่")
                        .font(.system(size: 12))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SWUTheme.Colors.card)
                .cornerRadius(24)
                .softShadow()
            }
        }
        .frame(height: 130)
        .padding(.horizontal, 4)
        .padding(.bottom, 4)
    }

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: Date())
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                Text(greetingMessage)
                    .font(.system(size: 13))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                    .tracking(-0.1)
                
                Text(authViewModel.currentStudent?.name ?? "Siwakorn P.")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Text("Dashboard")
                    .font(.system(size: 32, weight: .bold))
                    .tracking(-1.2)
                    .padding(.top, 10)
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                    .padding(.top, 6)
                    .tracking(-0.1)
            }

            Spacer()

            HStack(spacing: 10) {
                Button(action: { showNotifications = true }) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(SWUTheme.Colors.foreground)
                            .frame(width: 40, height: 40)
                            .background(SWUTheme.Colors.card)
                            .clipShape(Circle())
                            .softShadow()
                        if notificationsViewModel.unreadCount > 0 {
                            Circle()
                                .fill(SWUTheme.Colors.primary)
                                .frame(width: 14, height: 14)
                                .overlay(
                                    Text("\(notificationsViewModel.unreadCount)")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                )
                                .offset(x: 4, y: -4)
                        }
                    }
                }
                .buttonStyle(.plain)

                Text(initials)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.99, green: 0.65, blue: 0.78), Color(red: 0.88, green: 0.11, blue: 0.28)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .softShadow()
            }
        }
    }

    private var greetingMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "สวัสดีตอนเช้า"
        case 12..<17: return "สวัสดีตอนบ่าย"
        case 17..<21: return "สวัสดีตอนเย็น"
        default: return "สวัสดียามดึก"
        }
    }

    private var subtitle: String {
        if let p = authViewModel.currentStudent {
            let facultyShort = p.faculty.contains("Communication") ? "COSCI" : (p.faculty.contains("Engineering") ? "Engineering" : "Medicine")
            return "\(facultyShort) · ปี 3 · เทอม 2/2568"
        }
        return "Loading..."
    }

    private var initials: String {
        guard let name = authViewModel.currentStudent?.name else { return "··" }
        let parts = name.split(separator: " ")
        let first = parts.first.map { String($0.prefix(1)) } ?? ""
        let last = parts.count > 1 ? String(parts.last!.prefix(1)) : ""
        return (first + last).uppercased()
    }
}

#Preview {
    DashboardView()
}
