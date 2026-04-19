import SwiftUI

public struct AmbientBackground: View {
    public init() {}
    
    public var body: some View {
        ZStack {
            // Base background
            SWUTheme.Colors.background
                .ignoresSafeArea()
            
            // Soft red blur at top trailing
            Circle()
                .fill(SWUTheme.Colors.primary.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: 100, y: -150)
            
            // Soft red blur at bottom leading
            Ellipse()
                .fill(SWUTheme.Colors.primary.opacity(0.1))
                .frame(width: 400, height: 250)
                .blur(radius: 50)
                .offset(x: -100, y: 300)
        }
        .ignoresSafeArea()
    }
}

public struct AmbientBackgroundModifier: ViewModifier {
    public func body(content: Content) -> some View {
        ZStack {
            AmbientBackground()
            content
        }
    }
}

public extension View {
    func withAmbientBackground() -> some View {
        self.modifier(AmbientBackgroundModifier())
    }
}
