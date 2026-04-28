import SwiftUI

public struct BookingRowView: View {
    public let booking: Booking
    public let onCancel: () -> Void

    public init(booking: Booking, onCancel: @escaping () -> Void) {
        self.booking = booking
        self.onCancel = onCancel
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 10)
                .fill(statusColor.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "calendar")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(statusColor)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(booking.facilityName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                Text(dateLabel)
                    .font(.caption)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                StatusBadge(text: booking.status.rawValue.capitalized, backgroundColor: statusColor.opacity(0.15), textColor: statusColor)
            }

            Spacer()

            if booking.status == .upcoming {
                Button(action: onCancel) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(SWUTheme.Colors.destructive)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(SWUTheme.Colors.card)
        .cornerRadius(SWUTheme.Layout.radius)
        .overlay(
            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                .stroke(SWUTheme.Colors.border, lineWidth: 1)
        )
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM · HH:mm"
        let start = formatter.string(from: booking.slot.startTime)
        let endFormatter = DateFormatter()
        endFormatter.dateFormat = "HH:mm"
        let end = endFormatter.string(from: booking.slot.endTime)
        return "\(start) – \(end)"
    }

    private var statusColor: Color {
        switch booking.status {
        case .upcoming: return SWUTheme.Colors.info
        case .completed: return SWUTheme.Colors.success
        case .cancelled: return SWUTheme.Colors.mutedForeground
        }
    }
}
