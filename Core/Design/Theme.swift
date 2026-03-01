import SwiftUI

enum AppTheme: String, CaseIterable {
    case system
    case light
    case dark

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var displayName: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

// MARK: - Pro Themes

struct ProTheme: Identifiable {
    let id: String
    let name: String
    let primaryHex: String
    let backgroundHex: String

    static let allThemes: [ProTheme] = [
        ProTheme(id: "default", name: "Default Orange", primaryHex: "#FF8A50", backgroundHex: "#FFF8E7"),
        ProTheme(id: "ocean", name: "Ocean Breeze", primaryHex: "#4D96FF", backgroundHex: "#F0F7FF"),
        ProTheme(id: "sunset", name: "Sunset Vibes", primaryHex: "#FF6B6B", backgroundHex: "#FFF5F5"),
        ProTheme(id: "midnight", name: "Midnight", primaryHex: "#9B59B6", backgroundHex: "#1A1A2E"),
        ProTheme(id: "neon", name: "Neon Nights", primaryHex: "#6BCB77", backgroundHex: "#0A0A1A"),
        ProTheme(id: "candy", name: "Candy Pop", primaryHex: "#FF6B9D", backgroundHex: "#FFF0F5"),
    ]
}
