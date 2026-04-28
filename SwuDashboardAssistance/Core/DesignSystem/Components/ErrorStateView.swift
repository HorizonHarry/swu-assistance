import SwiftUI

public struct ErrorStateView: View {
    let error: String
    let retryAction: () -> Void
    
    public init(error: String, retryAction: @escaping () -> Void) {
        self.error = error
        self.retryAction = retryAction
    }
    
    public var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(SWUTheme.Colors.destructive)
            
            Text("เกิดข้อผิดพลาด")
                .font(.headline)
                .foregroundColor(SWUTheme.Colors.foreground)
            
            Text(error)
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: retryAction) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("ลองใหม่อีกครั้ง")
                }
                .font(.system(.body, design: .default).weight(.semibold))
                .foregroundColor(SWUTheme.Colors.primaryForeground)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(SWUTheme.Colors.primary)
                .cornerRadius(SWUTheme.Layout.radius)
            }
            .padding(.top, 8)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(SWUTheme.Colors.card)
        .cornerRadius(SWUTheme.Layout.radius)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}
