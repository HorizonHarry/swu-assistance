import SwiftUI

public struct ApplicationRowView: View {
    public let application: Application

    public init(application: Application) {
        self.application = application
    }

    public var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 10)
                .fill(statusColor.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(statusColor)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(application.opportunityTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                    .lineLimit(2)
                Text("สมัครเมื่อ \(dateLabel)")
                    .font(.caption)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }

            Spacer()
            StatusBadge(text: application.status.rawValue, backgroundColor: statusColor.opacity(0.15), textColor: statusColor)
        }
        .padding(14)
        .background(SWUTheme.Colors.card)
        .cornerRadius(SWUTheme.Layout.radius)
        .overlay(
            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                .stroke(SWUTheme.Colors.border, lineWidth: 1)
        )
    }

    private var icon: String {
        switch application.status {
        case .pending: return "hourglass"
        case .accepted: return "checkmark.circle.fill"
        case .rejected: return "xmark.circle.fill"
        }
    }

    private var statusColor: Color {
        switch application.status {
        case .pending: return SWUTheme.Colors.warning
        case .accepted: return SWUTheme.Colors.success
        case .rejected: return SWUTheme.Colors.destructive
        }
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: application.appliedDate)
    }
}
