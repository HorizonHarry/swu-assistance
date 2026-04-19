import SwiftUI

public struct PrimaryButton: View {
    public let title: String
    public let action: () -> Void
    
    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.body, design: .default).weight(.semibold))
                .foregroundColor(SWUTheme.Colors.primaryForeground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(SWUTheme.Colors.primary)
                .cornerRadius(SWUTheme.Layout.radius)
        }
    }
}
