import SwiftUI

/// The built-in themes. Raw values are persisted: never rename them.
enum Theme: String, CaseIterable, Identifiable, Codable, Sendable {
    case ember, midnightRose, graphiteCobalt, obsidianLime, midnightCoral, forestViolet

    static let standard = Theme.graphiteCobalt

    var id: Self { self }

    var name: String {
        switch self {
        case .ember: "Ember"
        case .midnightRose: "Midnight Rose"
        case .graphiteCobalt: "Graphite Cobalt"
        case .obsidianLime: "Obsidian Lime"
        case .midnightCoral: "Midnight Coral"
        case .forestViolet: "Forest Violet"
        }
    }

    /// The two base colors in the order the design guide lists them, then the accent.
    private var colors: (RGB, RGB, accent: RGB) {
        switch self {
        case .ember: (RGB(0xF3EEE3), RGB(0x111111), RGB(0xD9541E))
        case .midnightRose: (RGB(0x0F1B3D), RGB(0xFFFFFF), RGB(0xFF3D8B))
        case .graphiteCobalt: (RGB(0x1E1E1C), RGB(0xD8CBB3), RGB(0x2F6BFF))
        case .obsidianLime: (RGB(0x0B0B0C), RGB(0xFFFFFF), RGB(0xC6F432))
        case .midnightCoral: (RGB(0x14213D), RGB(0xF4EDE0), RGB(0xFF6B5B))
        case .forestViolet: (RGB(0x1F3D2B), RGB(0xE8DCC4), RGB(0x8B5CF6))
        }
    }

    var lightBase: RGB { colors.0.luminance > colors.1.luminance ? colors.0 : colors.1 }
    var darkBase: RGB { colors.0.luminance > colors.1.luminance ? colors.1 : colors.0 }
    var accent: RGB { colors.accent }

    func palette(_ scheme: ColorScheme) -> Palette {
        Palette(theme: self, isDark: scheme == .dark)
    }
}

enum Appearance: String, CaseIterable, Identifiable, Codable, Sendable {
    case system, light, dark

    var id: Self { self }

    var name: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    /// `nil` follows macOS.
    var nsAppearance: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }
}
