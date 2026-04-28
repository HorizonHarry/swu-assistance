import SwiftUI

public struct OpportunityCard: View {
    public let opportunity: Opportunity
    public let isFavorite: Bool
    public let hasApplied: Bool
    public let onToggleFavorite: (() -> Void)?

    public init(opportunity: Opportunity, isFavorite: Bool = false, hasApplied: Bool = false, onToggleFavorite: (() -> Void)? = nil) {
        self.opportunity = opportunity
        self.isFavorite = isFavorite
        self.hasApplied = hasApplied
        self.onToggleFavorite = onToggleFavorite
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(opportunity.title)
                        .font(.headline)
                        .foregroundColor(SWUTheme.Colors.foreground)
                        .lineLimit(2)

                    Text(opportunity.subtitle)
                        .font(.subheadline)
                        .foregroundColor(SWUTheme.Colors.primary)
                }
                Spacer()

                if let onToggleFavorite {
                    Button(action: onToggleFavorite) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(isFavorite ? SWUTheme.Colors.primary : SWUTheme.Colors.mutedForeground)
                            .padding(8)
                            .background(SWUTheme.Colors.muted)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }

                ZStack {
                    Circle()
                        .fill(SWUTheme.Colors.muted)
                        .frame(width: 40, height: 40)
                    Image(systemName: iconForType)
                        .foregroundColor(SWUTheme.Colors.primary)
                }
            }

            HStack(spacing: 12) {
                if let gpa = opportunity.requiredGPA {
                    HStack(spacing: 4) {
                        Image(systemName: "graduationcap.fill")
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                        Text("GPA \(String(format: "%.2f", gpa))+")
                            .font(.caption)
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                    }
                }

                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .foregroundColor(deadlineColor)
                    Text(daysRemaining)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(deadlineColor)
                }

                if hasApplied {
                    StatusBadge(text: "สมัครแล้ว", backgroundColor: SWUTheme.Colors.success.opacity(0.15), textColor: SWUTheme.Colors.success)
                }
            }

            HStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(opportunity.tags, id: \.self) { tag in
                            StatusBadge(text: tag, backgroundColor: SWUTheme.Colors.muted, textColor: SWUTheme.Colors.foreground)
                        }
                    }
                }

                Spacer()

                Image(systemName: "chevron.right.circle.fill")
                    .resizable()
                    .frame(width: 28, height: 28)
                    .foregroundColor(SWUTheme.Colors.foreground)
            }
        }
        .cardStyle()
    }

    private var iconForType: String {
        switch opportunity.type.lowercased() {
        case "exchange": return "airplane"
        case "scholarship": return "banknote"
        case "activity": return "figure.run"
        case "internship": return "briefcase.fill"
        case "competition": return "trophy.fill"
        default: return "star.fill"
        }
    }

    private var daysRemaining: String {
        guard let deadline = opportunity.deadline else { return "ไม่มีกำหนด" }
        let diff = Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
        if diff < 0 {
            return "หมดเขตแล้ว"
        } else if diff == 0 {
            return "หมดเขตวันนี้"
        } else if diff <= 7 {
            return "เหลือ \(diff) วัน"
        } else {
            return "\(diff) วัน"
        }
    }

    private var deadlineColor: Color {
        guard let deadline = opportunity.deadline else { return SWUTheme.Colors.mutedForeground }
        let diff = Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
        if diff < 0 { return SWUTheme.Colors.destructive }
        if diff <= 3 { return SWUTheme.Colors.destructive }
        if diff <= 7 { return SWUTheme.Colors.warning }
        return SWUTheme.Colors.primary
    }
}
