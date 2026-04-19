import SwiftUI

public struct StatusBadge: View {
    public let text: String
    public let backgroundColor: Color
    public let textColor: Color
    
    public init(text: String, backgroundColor: Color = SWUTheme.Colors.muted, textColor: Color = SWUTheme.Colors.mutedForeground) {
        self.text = text
        self.backgroundColor = backgroundColor
        self.textColor = textColor
    }
    
    public var body: some View {
        Text(text)
            .font(.caption.weight(.medium))
            .foregroundColor(textColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .cornerRadius(SWUTheme.Layout.radius - 4)
    }
}
