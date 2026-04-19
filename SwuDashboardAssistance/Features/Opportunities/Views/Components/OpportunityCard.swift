import SwiftUI

public struct OpportunityCard: View {
    public let opportunity: Opportunity
    
    public init(opportunity: Opportunity) {
        self.opportunity = opportunity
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
                
                // Type Icon
                ZStack {
                    Circle()
                        .fill(SWUTheme.Colors.muted)
                        .frame(width: 40, height: 40)
                    Image(systemName: iconForType)
                        .foregroundColor(SWUTheme.Colors.primary)
                }
            }
            
            // Requirements & Deadline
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
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                    Text(daysRemaining)
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.primary)
                }
            }
            
            // Tags & Action
            HStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(opportunity.tags, id: \.self) { tag in
                            StatusBadge(text: tag, backgroundColor: SWUTheme.Colors.muted, textColor: SWUTheme.Colors.foreground)
                        }
                    }
                }
                
                Spacer()
                
                Button(action: {
                    // Mock Learn More
                }) {
                    Image(systemName: "chevron.right.circle.fill")
                        .resizable()
                        .frame(width: 28, height: 28)
                        .foregroundColor(SWUTheme.Colors.foreground)
                }
            }
        }
        .cardStyle()
    }
    
    private var iconForType: String {
        switch opportunity.type.lowercased() {
        case "exchange": return "airplane"
        case "scholarship": return "banknote"
        case "activity": return "figure.run"
        default: return "star.fill"
        }
    }
    
    private var daysRemaining: String {
        guard let deadline = opportunity.deadline else { return "No Deadline" }
        let diff = Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
        if diff < 0 {
            return "Expired"
        } else if diff == 0 {
            return "Ends Today"
        } else {
            return "\(diff) days left"
        }
    }
}
