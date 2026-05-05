import SwiftUI
import UIKit

// SWU Theme Configuration
public struct SWUTheme {
    public struct Colors {
        // Backgrounds
        public static let background = Color.dynamic(light: "#FFFFFF", dark: "#09090B")
        public static let foreground = Color.dynamic(light: "#09090B", dark: "#FAFAFA")

        // Primary (SWU Red)
        public static let primary = Color(hex: "#E11D48")
        public static let primaryDark = Color(hex: "#BE123C")
        public static let primaryLight = Color(hex: "#FB7185")
        public static let primarySoft = Color(hex: "#FCA5C7")
        public static let primaryForeground = Color(hex: "#FFFFFF")

        // Accents
        public static let amber = Color(hex: "#F59E0B")
        public static let amberLight = Color(hex: "#FBBF24")
        public static let indigo = Color(hex: "#4F46E5")
        public static let indigoLight = Color(hex: "#818CF8")
        public static let emerald = Color(hex: "#10B981")

        // Muted / Secondary
        public static let muted = Color.dynamic(light: "#F4F4F5", dark: "#27272A")
        public static let mutedForeground = Color.dynamic(light: "#71717A", dark: "#A1A1AA")
        public static let chip = Color.dynamic(light: "#F4F4F5", dark: "#27272A")

        // Borders & Surfaces
        public static let border = Color.dynamic(light: "#E4E4E7", dark: "#27272A")
        public static let card = Color.dynamic(light: "#FFFFFF", dark: "#18181B")
        
        // Semantics
        public static let destructive = Color(hex: "#EF4444") // Red
        public static let success = Color(hex: "#10B981") // Emerald
        public static let warning = Color(hex: "#F59E0B") // Amber
        public static let info = Color(hex: "#3B82F6") // Blue
        
        // Professor Mode Specific Colors
        public struct Professor {
            public static let primaryBlue = Color(hex: "#3B5BDB")
            public static let darkNavy = Color(hex: "#1B2A6B")
            public static let pageBackground = Color.dynamic(light: "#F0F4FF", dark: "#0A0D1F")
            public static let cardBackground = Color.dynamic(light: "#FFFFFF", dark: "#121A3B")
            public static let cardAccent = Color.dynamic(light: "#EBF1FF", dark: "#1B2A6B")
            public static let cardBorder = Color.dynamic(light: "#D4DCF7", dark: "#273775")
            public static let tintedBorder = Color.dynamic(light: "#C2D0F8", dark: "#3B5BDB")
            
            public static let textPrimary = Color.dynamic(light: "#1B2A6B", dark: "#EBF1FF")
            public static let textSecondary = Color.dynamic(light: "#6B7CB5", dark: "#93B8FF")
            public static let textOnBlueLight = Color(hex: "#EBF1FF")
            public static let textOnBlueMuted = Color(hex: "#93B8FF")
            public static let textOnBlueSubtle = Color(hex: "#C2D0F8")
            
            public static let secondarySubject = Color(hex: "#7C3AED")
            public static let secondaryBadgeBg = Color.dynamic(light: "#F0EBFF", dark: "#2F195F")
        }
    }

    public struct Layout {
        public static let radius: CGFloat = 12.0
        public static let cardRadius: CGFloat = 20.0
        public static let heroRadius: CGFloat = 24.0
    }

    public struct Spacing {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 16
        public static let lg: CGFloat = 24
        public static let xl: CGFloat = 32
    }

    public struct Typography {
        public static let hero = Font.system(size: 32, weight: .bold)
        public static let title = Font.system(size: 22, weight: .bold)
        public static let headline = Font.system(size: 17, weight: .semibold)
        public static let body = Font.system(size: 15, weight: .regular)
        public static let subheadline = Font.system(size: 14, weight: .medium)
        public static let caption = Font.system(size: 12, weight: .regular)
        public static let captionBold = Font.system(size: 12, weight: .semibold)
    }
}

// Helper for dynamic colors
public extension Color {
    static func dynamic(light: String, dark: String) -> Color {
        Color(UIColor { traitCollection in
            return traitCollection.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

// Hex Color Converter
public extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

public extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue:  CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
