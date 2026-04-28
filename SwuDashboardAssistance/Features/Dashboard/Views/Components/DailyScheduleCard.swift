import SwiftUI

public struct DailyScheduleCard: View {
    public let items: [DailyScheduleItem]

    public init(items: [DailyScheduleItem]) {
        self.items = items
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("วันนี้ · \(items.count) items")
                    .font(.system(size: 14, weight: .bold))
                    .tracking(-0.2)
                    .foregroundColor(SWUTheme.Colors.foreground)
                Spacer()
                HStack(spacing: 3) {
                    Text("ดูทั้งหมด")
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .bold))
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.primary)
            }
            .padding(.bottom, 12)

            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(item.accent.color)
                        .frame(width: 3, height: 32)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(item.title)
                            .font(.system(size: 13, weight: .semibold))
                            .tracking(-0.15)
                            .foregroundColor(SWUTheme.Colors.foreground)
                        Text(item.subtitle)
                            .font(.system(size: 11))
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                    }

                    Spacer()

                    Text(item.tag)
                        .font(.system(size: 9, weight: .bold))
                        .tracking(0.6)
                        .foregroundColor(item.accent.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(item.accent.color.opacity(0.1))
                        .cornerRadius(6)
                }
                .padding(.vertical, 10)
                .overlay(
                    Rectangle()
                        .fill(SWUTheme.Colors.border)
                        .frame(height: 0.5)
                        .opacity(idx == 0 ? 0 : 1),
                    alignment: .top
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(SWUTheme.Colors.card)
        .cornerRadius(SWUTheme.Layout.cardRadius)
        .softShadow()
    }
}
