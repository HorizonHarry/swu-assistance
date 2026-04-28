import SwiftUI
import Combine

public enum ToastStyle {
    case success, error, info, warning

    var color: Color {
        switch self {
        case .success: return SWUTheme.Colors.success
        case .error: return SWUTheme.Colors.destructive
        case .info: return SWUTheme.Colors.info
        case .warning: return SWUTheme.Colors.warning
        }
    }

    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.octagon.fill"
        case .info: return "info.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }
}

public struct ToastMessage: Identifiable, Equatable {
    public let id = UUID()
    public let style: ToastStyle
    public let title: String
    public let subtitle: String?
    public let duration: Double

    public init(style: ToastStyle, title: String, subtitle: String? = nil, duration: Double = 3.0) {
        self.style = style
        self.title = title
        self.subtitle = subtitle
        self.duration = duration
    }

    public static func == (lhs: ToastMessage, rhs: ToastMessage) -> Bool {
        lhs.id == rhs.id
    }
}

@MainActor
public final class ToastCenter: ObservableObject {
    public static let shared = ToastCenter()

    @Published public var current: ToastMessage? = nil
    private var dismissTask: Task<Void, Never>? = nil

    private init() {}

    public func show(_ message: ToastMessage) {
        dismissTask?.cancel()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            current = message
        }
        dismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(message.duration * 1_000_000_000))
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.25)) {
                    self?.current = nil
                }
            }
        }
    }

    public func success(_ title: String, subtitle: String? = nil) {
        show(ToastMessage(style: .success, title: title, subtitle: subtitle))
    }

    public func error(_ title: String, subtitle: String? = nil) {
        show(ToastMessage(style: .error, title: title, subtitle: subtitle))
    }

    public func info(_ title: String, subtitle: String? = nil) {
        show(ToastMessage(style: .info, title: title, subtitle: subtitle))
    }

    public func dismiss() {
        dismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            current = nil
        }
    }
}

public struct ToastOverlay: View {
    @ObservedObject private var center = ToastCenter.shared

    public init() {}

    public var body: some View {
        VStack {
            if let message = center.current {
                ToastView(message: message, onClose: { center.dismiss() })
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
            }
            Spacer()
        }
        .allowsHitTesting(center.current != nil)
    }
}

struct ToastView: View {
    let message: ToastMessage
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: message.style.icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(message.style.color)

            VStack(alignment: .leading, spacing: 2) {
                Text(message.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                if let subtitle = message.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
            }
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                    .padding(4)
            }
        }
        .padding(14)
        .background(SWUTheme.Colors.card)
        .cornerRadius(SWUTheme.Layout.radius)
        .overlay(
            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                .stroke(message.style.color.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 4)
    }
}

public extension View {
    func withToastOverlay() -> some View {
        ZStack(alignment: .top) {
            self
            ToastOverlay()
        }
    }
}
