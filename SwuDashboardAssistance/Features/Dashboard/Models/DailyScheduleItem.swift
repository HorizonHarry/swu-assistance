import SwiftUI

public struct DailyScheduleItem: Identifiable {
    public let id = UUID()
    public let title: String
    public let subtitle: String
    public let tag: String
    public let accent: Accent
    public let startDate: Date?
    public let endDate: Date?

    public enum Accent {
        case red, amber, indigo, emerald
        public var color: Color {
            switch self {
            case .red: return SWUTheme.Colors.primary
            case .amber: return SWUTheme.Colors.amber
            case .indigo: return SWUTheme.Colors.indigo
            case .emerald: return SWUTheme.Colors.emerald
            }
        }
    }

    public init(title: String, subtitle: String, tag: String, accent: Accent, startDate: Date? = nil, endDate: Date? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.tag = tag
        self.accent = accent
        self.startDate = startDate
        self.endDate = endDate
    }
}
