import SwiftUI

public struct CardStyleModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .padding()
            .background(SWUTheme.Colors.card)
            .cornerRadius(SWUTheme.Layout.radius)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
            )
    }
}

public struct SoftShadowModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content.shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 4)
    }
}

public struct ShimmerModifier: ViewModifier {
    @State private var isInitialState = true

    public func body(content: Content) -> some View {
        content
            .mask(
                LinearGradient(
                    gradient: .init(colors: [.black.opacity(0.3), .black, .black.opacity(0.3)]),
                    startPoint: (isInitialState ? .init(x: -0.3, y: -0.3) : .init(x: 1, y: 1)),
                    endPoint: (isInitialState ? .init(x: 0, y: 0) : .init(x: 1.3, y: 1.3))
                )
            )
            .animation(.linear(duration: 1.5).delay(0.25).repeatForever(autoreverses: false), value: isInitialState)
            .onAppear {
                isInitialState = false
            }
    }
}

public extension View {
    func cardStyle() -> some View { self.modifier(CardStyleModifier()) }
    func softShadow() -> some View { self.modifier(SoftShadowModifier()) }
    func shimmer() -> some View { self.modifier(ShimmerModifier()) }
}
