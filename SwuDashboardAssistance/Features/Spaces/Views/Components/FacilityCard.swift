import SwiftUI

public struct FacilityCard: View {
    public let facility: Facility
    
    public init(facility: Facility) {
        self.facility = facility
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(facility.name)
                        .font(.headline)
                        .foregroundColor(SWUTheme.Colors.foreground)
                    Text(facility.location)
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                Spacer()
                
                // Density Indicator
                HStack(spacing: 4) {
                    Circle()
                        .fill(densityColor)
                        .frame(width: 8, height: 8)
                    Text("\(facility.density)% Full")
                        .font(.caption.bold())
                        .foregroundColor(SWUTheme.Colors.foreground)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(densityColor.opacity(0.15))
                .cornerRadius(20)
            }
            
            Text(facility.description)
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
                .lineLimit(2)
            
            HStack {
                StatusBadge(text: facility.category, backgroundColor: SWUTheme.Colors.muted, textColor: SWUTheme.Colors.foreground)
                if facility.isFree {
                    StatusBadge(text: "Free", backgroundColor: Color.green.opacity(0.2), textColor: .green)
                }
                Spacer()
                
                Button(action: {
                    // Mock booking action
                }) {
                    Text("Book Space")
                        .font(.caption.bold())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(SWUTheme.Colors.primary)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                }
            }
        }
        .cardStyle()
    }
    
    private var densityColor: Color {
        switch facility.density {
        case 0..<40: return .green
        case 40..<75: return .orange
        default: return .red
        }
    }
}
