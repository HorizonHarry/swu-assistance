import SwiftUI

struct OpportunityBanner: View {
    let item: DashboardOpportunityCarouselItem
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                if item.gradient.count >= 2 {
                    LinearGradient(
                        colors: item.gradient,
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .frame(width: 44, height: 44)
                    .cornerRadius(12)
                } else {
                    Color.blue
                        .frame(width: 44, height: 44)
                        .cornerRadius(12)
                }
                
                Image(systemName: "sparkles")
                    .foregroundColor(.white)
                    .font(.system(size: 20))
            }
            
            VStack(alignment: .leading, spacing: 1) {
                Text("OPPORTUNITY ใหม่")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.3)
                    .foregroundColor(item.gradient.last ?? SWUTheme.Colors.indigo)
                
                Text(item.title)
                    .font(.system(size: 14, weight: .semibold))
                    .tracking(-0.2)
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Text("\(item.subtitle) · เหลือ \(item.daysLeft) วัน")
                    .font(.system(size: 11))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            
            Spacer()
            
            ZStack {
                Circle()
                    .fill(SWUTheme.Colors.border.opacity(0.5))
                    .frame(width: 34, height: 34)
                Image(systemName: "arrow.right")
                    .font(.system(size: 14))
                    .foregroundColor(item.gradient.last ?? SWUTheme.Colors.indigo)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(SWUTheme.Colors.card)
        .cornerRadius(18)
        .softShadow()
    }
}

