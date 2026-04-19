import SwiftUI

public struct CardStyleModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .padding()
            .background(SWUTheme.Colors.card)
            .cornerRadius(SWUTheme.Layout.radius)
            // Subtle shadow from Tailwind specs
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            // Delicate border
            .overlay(
                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
            )
    }
}

public extension View {
    func cardStyle() -> some View {
        self.modifier(CardStyleModifier())
    }
}
