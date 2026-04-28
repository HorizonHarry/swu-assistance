import SwiftUI

struct AcademicMetricsView: View {
    let gpax: Double
    let creditsEarned: Int
    let creditsTotal: Int
    
    var body: some View {
        HStack(spacing: 10) {
            // GPAX
            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(SWUTheme.Colors.indigo.opacity(0.12))
                        .frame(width: 28, height: 28)
                    Image(systemName: "star.fill")
                        .font(.system(size: 14))
                        .foregroundColor(SWUTheme.Colors.indigo)
                }
                .padding(.bottom, 10)
                
                Text("GPAX")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                
                Text(String(format: "%.2f", gpax))
                    .font(.system(size: 26, weight: .bold))
                    .tracking(-0.8)
                    .padding(.top, 2)
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                Text("Top 15%")
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(SWUTheme.Colors.indigo.opacity(0.1))
                    .foregroundColor(SWUTheme.Colors.indigo)
                    .cornerRadius(6)
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(SWUTheme.Colors.card)
            .cornerRadius(18)
            .softShadow()
            
            // CREDITS
            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(SWUTheme.Colors.amber.opacity(0.12))
                        .frame(width: 28, height: 28)
                    Image(systemName: "book.fill")
                        .font(.system(size: 14))
                        .foregroundColor(SWUTheme.Colors.amber)
                }
                .padding(.bottom, 10)
                
                Text("CREDITS")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                
                HStack(alignment: .bottom, spacing: 2) {
                    Text("\(creditsEarned)")
                        .font(.system(size: 26, weight: .bold))
                        .tracking(-0.8)
                    Text("/\(creditsTotal)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                .padding(.top, 2)
                .foregroundColor(SWUTheme.Colors.foreground)
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(SWUTheme.Colors.border)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(SWUTheme.Colors.amber)
                            .frame(width: geo.size.width * CGFloat(Double(creditsEarned) / Double(creditsTotal)))
                    }
                }
                .frame(height: 4)
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(SWUTheme.Colors.card)
            .cornerRadius(18)
            .softShadow()
        }
    }
}
