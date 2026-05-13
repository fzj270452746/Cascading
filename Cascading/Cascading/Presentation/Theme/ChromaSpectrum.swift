//
//  ChromaSpectrum.swift
//  Cascading
//
//  Centralized color palette — warm neutral / organic green aesthetic.
//

import UIKit

enum ChromaSpectrum {

    // MARK: - Background Layer
    static var abyssBackground: UIColor { ThemeManager.current.backgroundPrimary }
    static var voidSurface: UIColor { ThemeManager.current.backgroundSecondary }
    static var deepCardBackground: UIColor { ThemeManager.current.surfaceCard }
    static var translucentPanel: UIColor { ThemeManager.current.surfaceOverlay }

    // MARK: - Primary Accent Hues
    static var electricCyan: UIColor { ThemeManager.current.accentPrimary }
    static var plasmaViolet: UIColor { ThemeManager.current.accentSecondary }
    static var neonMagenta: UIColor { ThemeManager.current.accentTertiary }
    static let auroraGreen        = UIColor(hex: "#4A8C6F")   // forest green
    static let solarFlare         = UIColor(hex: "#C8922A")   // amber
    static let emberOrange        = UIColor(hex: "#D4724A")   // warm sienna

    // MARK: - Text
    static var primaryText: UIColor { ThemeManager.current.textPrimary }
    static var subduedText: UIColor { ThemeManager.current.textSecondary }
    static var accentText: UIColor { ThemeManager.current.textAccent }

    // MARK: - Token-specific colors
    static let ceruleanToken      = UIColor(hex: "#4A7FA5")   // muted blue
    static let vermilionToken     = UIColor(hex: "#C0614A")   // terracotta
    static let jadeToken          = UIColor(hex: "#4A8C6F")   // forest green
    static let goldenToken        = UIColor(hex: "#C8922A")   // amber
    static let amethystToken      = UIColor(hex: "#7A6EA0")   // dusty lavender
    static let rubyToken          = UIColor(hex: "#B85555")   // muted red
    static let sapphireToken      = UIColor(hex: "#4A6FA5")   // steel blue
    static let emeraldToken       = UIColor(hex: "#3D7A5F")   // sage green

    // MARK: - Gradient pairs
    static var primaryGradientPair: [CGColor] {
        ThemeManager.current.gradientPrimary
    }
    static var accentGradientPair: [CGColor] {
        ThemeManager.current.gradientAccent
    }
    static var successGradientPair: [CGColor] {
        ThemeManager.current.gradientSuccess
    }

    // MARK: - Divider & Border
    static var hairlineBorder: UIColor { ThemeManager.current.borderHairline }
    static var activeBorder: UIColor { ThemeManager.current.borderActive }

    // MARK: - Apply global theme
    static func applyGlobalTheme() {
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = abyssBackground
            appearance.titleTextAttributes = [.foregroundColor: primaryText]
            UINavigationBar.appearance().standardAppearance = appearance
            UINavigationBar.appearance().scrollEdgeAppearance = appearance
        }
        UINavigationBar.appearance().barStyle = .default
        UINavigationBar.appearance().tintColor = electricCyan

        UITabBar.appearance().barStyle = .default
        UITabBar.appearance().isTranslucent = true
        UITabBar.appearance().backgroundColor = deepCardBackground
        UITabBar.appearance().tintColor = electricCyan
        UITabBar.appearance().unselectedItemTintColor = subduedText

        UITableView.appearance().backgroundColor = abyssBackground
        UITableViewCell.appearance().backgroundColor = .clear
        UIScrollView.appearance().keyboardDismissMode = .interactive
    }
}

extension UIColor {
    convenience init(hex: String) {
        var sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if sanitized.hasPrefix("#") { sanitized.removeFirst() }

        let scanner = Scanner(string: sanitized)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
