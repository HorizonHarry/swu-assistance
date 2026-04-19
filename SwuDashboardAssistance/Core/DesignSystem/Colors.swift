import SwiftUI

// SWU Theme Configuration
public struct SWUTheme {
    public struct Colors {
        // Backgrounds
        public static let background = Color(hex: "#FFFFFF")
        public static let foreground = Color(hex: "#09090B")
        
        // Primary (SWU Red)
        public static let primary = Color(hex: "#E11D48")
        public static let primaryForeground = Color(hex: "#FFFFFF")
        
        // Muted / Secondary
        public static let muted = Color(hex: "#F4F4F5")
        public static let mutedForeground = Color(hex: "#71717A")
        
        // Accents & Borders
        public static let border = Color(hex: "#E4E4E7")
        public static let card = Color(hex: "#FFFFFF")
    }
    
    public struct Layout {
        public static let radius: CGFloat = 12.0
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
