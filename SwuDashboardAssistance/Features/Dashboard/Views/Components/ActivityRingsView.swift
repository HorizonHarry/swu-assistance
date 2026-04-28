import SwiftUI

public struct ActivityRingsView: View {
    public let size: CGFloat
    public let values: [Double] // Expected 3 values for nested rings
    
    public init(size: CGFloat = 80, values: [Double]) {
        self.size = size
        self.values = values
    }
    
    public var body: some View {
        ZStack {
            // Background circles
            ForEach(0..<values.count, id: \.self) { index in
                Circle()
                    .stroke(ringColor(for: index).opacity(0.15), lineWidth: size * 0.1)
                    .frame(width: ringSize(for: index), height: ringSize(for: index))
            }
            
            // Progress circles
            ForEach(0..<values.count, id: \.self) { index in
                Circle()
                    .trim(from: 0, to: CGFloat(values[index]))
                    .stroke(
                        ringColor(for: index),
                        style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round)
                    )
                    .frame(width: ringSize(for: index), height: ringSize(for: index))
                    .rotationEffect(.degrees(-90))
            }
        }
        .frame(width: size, height: size)
    }
    
    private func ringSize(for index: Int) -> CGFloat {
        // Each inner ring is smaller
        let reduction = size * 0.25
        return size - (reduction * CGFloat(index))
    }
    
    private func ringColor(for index: Int) -> Color {
        let colors = [SWUTheme.Colors.primary, SWUTheme.Colors.amber, SWUTheme.Colors.emerald]
        if index < colors.count {
            return colors[index]
        }
        return SWUTheme.Colors.primary
    }
}
