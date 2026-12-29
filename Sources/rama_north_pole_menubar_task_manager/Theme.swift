import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case light
    case dark
    case system

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .system: return "System"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}

struct ThemeColors {
    // Background colors
    let canvas: Color
    let canvasGradientStart: Color
    let canvasGradientEnd: Color

    // Card colors
    let cardBackground: Color
    let cardBorder: Color
    let cardHover: Color

    // Text colors
    let primaryText: Color
    let secondaryText: Color
    let tertiaryText: Color
    let placeholderText: Color

    // Accent colors
    let accent: Color
    let accentGradientStart: Color
    let accentGradientEnd: Color

    // Status colors
    let success: Color
    let warning: Color
    let danger: Color

    // Input colors
    let inputBackground: Color
    let inputBorder: Color
    let inputFocus: Color

    // Button colors
    let buttonBackground: Color
    let buttonText: Color
    let buttonBackgroundHover: Color

    static func theme(for colorScheme: ColorScheme?) -> ThemeColors {
        let isDark = colorScheme == .dark

        if isDark {
            return ThemeColors(
                // Background
                canvas: Color(red: 0.08, green: 0.08, blue: 0.12),
                canvasGradientStart: Color(red: 0.08, green: 0.08, blue: 0.12),
                canvasGradientEnd: Color(red: 0.12, green: 0.1, blue: 0.16),

                // Card
                cardBackground: Color.white.opacity(0.06),
                cardBorder: Color.white.opacity(0.08),
                cardHover: Color.white.opacity(0.1),

                // Text
                primaryText: Color.white,
                secondaryText: Color.white.opacity(0.7),
                tertiaryText: Color.white.opacity(0.5),
                placeholderText: Color.white.opacity(0.4),

                // Accent
                accent: Color(red: 0.5, green: 0.7, blue: 1.0),
                accentGradientStart: Color(red: 0.4, green: 0.7, blue: 1.0),
                accentGradientEnd: Color(red: 0.6, green: 0.5, blue: 1.0),

                // Status
                success: Color.green,
                warning: Color.orange,
                danger: Color(red: 1.0, green: 0.4, blue: 0.4),

                // Input
                inputBackground: Color.white.opacity(0.04),
                inputBorder: Color.clear,
                inputFocus: Color.white.opacity(0.12),

                // Button
                buttonBackground: Color(red: 0.4, green: 0.6, blue: 1.0),
                buttonText: Color.white,
                buttonBackgroundHover: Color(red: 0.5, green: 0.7, blue: 1.0)
            )
        } else {
            return ThemeColors(
                // Background
                canvas: Color(red: 0.97, green: 0.97, blue: 0.99),
                canvasGradientStart: Color(red: 0.97, green: 0.97, blue: 0.99),
                canvasGradientEnd: Color(red: 0.95, green: 0.95, blue: 0.98),

                // Card
                cardBackground: Color.white,
                cardBorder: Color.black.opacity(0.08),
                cardHover: Color(red: 0.98, green: 0.98, blue: 1.0),

                // Text
                primaryText: Color.black,
                secondaryText: Color.black.opacity(0.7),
                tertiaryText: Color.black.opacity(0.5),
                placeholderText: Color.black.opacity(0.4),

                // Accent
                accent: Color.blue,
                accentGradientStart: Color(red: 0.3, green: 0.5, blue: 1.0),
                accentGradientEnd: Color(red: 0.5, green: 0.3, blue: 1.0),

                // Status
                success: Color.green,
                warning: Color.orange,
                danger: Color.red,

                // Input
                inputBackground: Color.black.opacity(0.03),
                inputBorder: Color.clear,
                inputFocus: Color.black.opacity(0.08),

                // Button
                buttonBackground: Color.blue,
                buttonText: Color.white,
                buttonBackgroundHover: Color(red: 0.3, green: 0.5, blue: 1.0)
            )
        }
    }
}

struct ThemeKey: EnvironmentKey {
    static let defaultValue = ThemeColors.theme(for: nil)
}

extension EnvironmentValues {
    var theme: ThemeColors {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}
