import SwiftUI

public struct NotificationsView: View {
    @StateObject private var viewModel = NotificationsViewModel()
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if viewModel.isLoading && viewModel.notifications.isEmpty {
                        ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                    } else if let error = viewModel.errorMessage, viewModel.notifications.isEmpty {
                        ErrorStateView(error: error) {
                            Task { await viewModel.fetchNotifications() }
                        }
                    } else if viewModel.notifications.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(viewModel.notifications) { n in
                                NotificationRowView(notification: n) {
                                    Task { await viewModel.markRead(n) }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .withAmbientBackground()
            .navigationTitle("การแจ้งเตือน")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await viewModel.fetchNotifications() }
            .task { await viewModel.fetchNotifications() }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("ปิด") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.unreadCount > 0 {
                        Button("อ่านทั้งหมด") {
                            Task { await viewModel.markAllRead() }
                        }
                        .font(.subheadline.weight(.semibold))
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 40))
                .foregroundColor(SWUTheme.Colors.mutedForeground)
            Text("ยังไม่มีการแจ้งเตือน")
                .font(.headline)
            Text("เมื่อมีประกาศใหม่จะแสดงที่นี่")
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

struct NotificationRowView: View {
    let notification: AppNotification
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(categoryColor.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: categoryIcon)
                        .foregroundColor(categoryColor)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(notification.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(SWUTheme.Colors.foreground)
                    Text(notification.body)
                        .font(.subheadline)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                        .lineLimit(2)
                    Text(relativeDate)
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }

                Spacer()

                if !notification.isRead {
                    Circle()
                        .fill(SWUTheme.Colors.primary)
                        .frame(width: 10, height: 10)
                }
            }
            .padding(14)
            .background(notification.isRead ? SWUTheme.Colors.card : SWUTheme.Colors.primary.opacity(0.05))
            .cornerRadius(SWUTheme.Layout.radius)
            .overlay(
                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var categoryIcon: String {
        switch notification.category {
        case .booking: return "calendar.badge.clock"
        case .opportunity: return "star.fill"
        case .announcement: return "megaphone.fill"
        case .system: return "gearshape.fill"
        }
    }

    private var categoryColor: Color {
        switch notification.category {
        case .booking: return SWUTheme.Colors.info
        case .opportunity: return SWUTheme.Colors.primary
        case .announcement: return SWUTheme.Colors.warning
        case .system: return SWUTheme.Colors.mutedForeground
        }
    }

    private var relativeDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        formatter.locale = Locale(identifier: "th_TH")
        return formatter.localizedString(for: notification.createdAt, relativeTo: Date())
    }
}

#Preview {
    NotificationsView()
}
