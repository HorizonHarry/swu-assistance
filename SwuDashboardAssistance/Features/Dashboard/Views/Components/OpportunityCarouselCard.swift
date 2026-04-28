import SwiftUI

public struct OpportunityCarouselCard: View {
    public let items: [DashboardOpportunityCarouselItem]

    public init(items: [DashboardOpportunityCarouselItem]) {
        self.items = items
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Opportunities")
                    .font(.system(size: 15, weight: .bold))
                    .tracking(-0.3)
                    .foregroundColor(SWUTheme.Colors.foreground)
                Spacer()
                Text("\(items.count) ใหม่")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.indigo)
            }
            .padding(.horizontal, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(items) { item in
                        carouselCard(item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 2)
            }
            .padding(.horizontal, -16)
        }
    }

    private func carouselCard(_ item: DashboardOpportunityCarouselItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(item.tag)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.6)
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.white.opacity(0.2))
                .clipShape(Capsule())

            Text(item.title)
                .font(.system(size: 16, weight: .bold))
                .tracking(-0.3)
                .foregroundColor(.white)
                .lineLimit(2)
                .padding(.top, 10)

            Text(item.subtitle)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.85))
                .padding(.top, 2)

            Spacer(minLength: 8)

            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 10, weight: .semibold))
                    Text("\(item.daysLeft) วัน")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(.white.opacity(0.9))

                Spacer()

                ZStack {
                    Circle().fill(Color.white.opacity(0.2))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 26, height: 26)
            }
        }
        .padding(14)
        .frame(width: 170, height: 140, alignment: .topLeading)
        .background(
            LinearGradient(
                colors: item.gradient,
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 4)
    }
}
