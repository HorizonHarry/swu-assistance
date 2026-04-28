import SwiftUI

struct MetricChip: View {
    let color: Color
    let label: String
    let value: String
    let sub: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .tracking(-0.5)
                .foregroundColor(SWUTheme.Colors.foreground)
            
            Text(sub)
                .font(.system(size: 10))
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MetricChipsView: View {
    let metrics: [DashboardMetric]
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(metrics) { metric in
                MetricChip(
                    color: metric.color,
                    label: metric.label,
                    value: metric.value,
                    sub: metric.sub
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(SWUTheme.Colors.card)
        .cornerRadius(18)
        .softShadow()
    }
}
