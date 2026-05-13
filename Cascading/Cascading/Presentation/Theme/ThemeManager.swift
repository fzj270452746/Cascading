import UIKit

enum AppThemeMode {
    case light
    case dark
    case system
}

struct AppTheme {
    let backgroundPrimary: UIColor
    let backgroundSecondary: UIColor
    let surfaceCard: UIColor
    let surfaceOverlay: UIColor
    let textPrimary: UIColor
    let textSecondary: UIColor
    let textAccent: UIColor
    let borderHairline: UIColor
    let borderActive: UIColor
    let accentPrimary: UIColor
    let accentSecondary: UIColor
    let accentTertiary: UIColor
    let gradientPrimary: [CGColor]
    let gradientAccent: [CGColor]
    let gradientSuccess: [CGColor]
}

enum ThemeManager {
    static var mode: AppThemeMode = .system

    static var current: AppTheme {
        let resolvedDarkMode: Bool
        switch mode {
        case .light:
            resolvedDarkMode = false
        case .dark:
            resolvedDarkMode = true
        case .system:
            resolvedDarkMode = UIScreen.main.traitCollection.userInterfaceStyle == .dark
        }

        return resolvedDarkMode ? darkTheme : lightTheme
    }

    static var lightTheme: AppTheme {
        AppTheme(
            backgroundPrimary: UIColor(hex: "#F7F5F0"),
            backgroundSecondary: UIColor(hex: "#EFEDE7"),
            surfaceCard: .white,
            surfaceOverlay: UIColor.white.withAlphaComponent(0.9),
            textPrimary: UIColor(hex: "#1C2B22"),
            textSecondary: UIColor(hex: "#7A8A80"),
            textAccent: UIColor(hex: "#3D7A5F"),
            borderHairline: UIColor(hex: "#1C2B22").withAlphaComponent(0.10),
            borderActive: UIColor(hex: "#3D7A5F").withAlphaComponent(0.55),
            accentPrimary: UIColor(hex: "#3D7A5F"),
            accentSecondary: UIColor(hex: "#5C6E7A"),
            accentTertiary: UIColor(hex: "#C0614A"),
            gradientPrimary: [UIColor(hex: "#3D7A5F").cgColor, UIColor(hex: "#4A8C6F").cgColor],
            gradientAccent: [UIColor(hex: "#C0614A").cgColor, UIColor(hex: "#D4724A").cgColor],
            gradientSuccess: [UIColor(hex: "#4A8C6F").cgColor, UIColor(hex: "#3D7A5F").cgColor]
        )
    }

    static var darkTheme: AppTheme {
        AppTheme(
            backgroundPrimary: UIColor(hex: "#111512"),
            backgroundSecondary: UIColor(hex: "#171D19"),
            surfaceCard: UIColor(hex: "#1C2420"),
            surfaceOverlay: UIColor(hex: "#1C2420").withAlphaComponent(0.9),
            textPrimary: UIColor(hex: "#E8EFEA"),
            textSecondary: UIColor(hex: "#9AA9A0"),
            textAccent: UIColor(hex: "#73B28D"),
            borderHairline: UIColor(hex: "#E8EFEA").withAlphaComponent(0.12),
            borderActive: UIColor(hex: "#73B28D").withAlphaComponent(0.55),
            accentPrimary: UIColor(hex: "#73B28D"),
            accentSecondary: UIColor(hex: "#89A2B0"),
            accentTertiary: UIColor(hex: "#DA876C"),
            gradientPrimary: [UIColor(hex: "#4F9775").cgColor, UIColor(hex: "#73B28D").cgColor],
            gradientAccent: [UIColor(hex: "#B96B50").cgColor, UIColor(hex: "#DA876C").cgColor],
            gradientSuccess: [UIColor(hex: "#3E7F61").cgColor, UIColor(hex: "#5FA983").cgColor]
        )
    }
}

