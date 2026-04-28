import SwiftUI

struct HeroNowCard: View {
    let title: String
    let timeRange: String
    let location: String
    let progress: Double // 0.0 to 1.0
    let progressLabel: String
    
    @State private var pulseOpacity = 1.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 6, height: 6)
                        .opacity(pulseOpacity)
                    
                    Text("LIVE NOW")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.6)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(SWUTheme.Colors.primary)
                .foregroundColor(.white)
                .cornerRadius(999)
                
                Text(timeRange)
                    .font(.system(size: 12))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .tracking(-0.5)
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Text(location)
                    .font(.system(size: 13))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                    .tracking(-0.1)
            }
            
            HStack(spacing: 10) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(SWUTheme.Colors.border)
                            .frame(height: 4)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(SWUTheme.Colors.primary)
                            .frame(width: geo.size.width * CGFloat(progress), height: 4)
                    }
                }
                .frame(height: 4)
                
                Text(progressLabel)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
        }
        .padding(18)
        .background(SWUTheme.Colors.card)
        .cornerRadius(18)
        .softShadow()
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                pulseOpacity = 0.3
            }
        }
    }
}
