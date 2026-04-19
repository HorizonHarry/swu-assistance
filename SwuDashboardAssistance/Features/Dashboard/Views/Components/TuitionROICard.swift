import SwiftUI

public struct TuitionROICard: View {
    public let savedAmount: Double
    public let baseTuition: Double = 25000.0 // Mock base tuition for calculation
    
    public init(savedAmount: Double) {
        self.savedAmount = savedAmount
    }
    
    public var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Tuition ROI Extractor")
                    .font(.headline)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                Spacer()
                Image(systemName: "banknote.fill")
                    .foregroundColor(SWUTheme.Colors.primary)
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("฿")
                    .font(.title2.bold())
                    .foregroundColor(SWUTheme.Colors.primary)
                Text(String(format: "%.0f", savedAmount))
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(SWUTheme.Colors.foreground)
                Text("Drawn Back")
                    .font(.subheadline)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                    .padding(.leading, 4)
                Spacer()
            }
            
            ProgressView(value: min(savedAmount / baseTuition, 1.0))
                .progressViewStyle(LinearProgressViewStyle(tint: SWUTheme.Colors.primary))
                .padding(.top, 5)
            
            HStack {
                Text("Goal: ฿\(Int(baseTuition))/term")
                    .font(.caption)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                Spacer()
                Text("\(Int((savedAmount / baseTuition) * 100))% Extracted")
                    .font(.caption.bold())
                    .foregroundColor(savedAmount >= baseTuition ? .green : SWUTheme.Colors.primary)
            }
        }
        .cardStyle()
    }
}
