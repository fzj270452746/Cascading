//
//  ChromaSpectrum.swift
//  Cascading
//
//  Centralized color palette with neon-gaming aesthetic.
//

import UIKit

enum ChromaSpectrum {

    // MARK: - Background Layer
    static let abyssBackground    = UIColor(hex: "#0A0E1A")
    static let voidSurface        = UIColor(hex: "#111827")
    static let deepCardBackground = UIColor(hex: "#141E30")
    static let translucentPanel   = UIColor(hex: "#141E30").withAlphaComponent(0.85)

    // MARK: - Primary Neon Hues
    static let electricCyan       = UIColor(hex: "#00D4FF")
    static let plasmaViolet       = UIColor(hex: "#7B2FFF")
    static let neonMagenta        = UIColor(hex: "#FF2D78")
    static let auroraGreen        = UIColor(hex: "#00FF88")
    static let solarFlare         = UIColor(hex: "#FFD700")
    static let emberOrange        = UIColor(hex: "#FF6B35")

    // MARK: - Text
    static let primaryText        = UIColor(hex: "#F0F4FF")
    static let subduedText        = UIColor(hex: "#8892B0")
    static let accentText         = UIColor(hex: "#00D4FF")

    // MARK: - Token-specific colors
    static let ceruleanToken      = UIColor(hex: "#00BFFF")
    static let vermilionToken     = UIColor(hex: "#FF416C")
    static let jadeToken          = UIColor(hex: "#3DDC84")
    static let goldenToken        = UIColor(hex: "#FFD700")
    static let amethystToken      = UIColor(hex: "#BF5AF2")
    static let rubyToken          = UIColor(hex: "#FF375F")
    static let sapphireToken      = UIColor(hex: "#5E5CE6")
    static let emeraldToken       = UIColor(hex: "#30D158")

    // MARK: - Gradient pairs
    static var primaryGradientPair: [CGColor] {
        [electricCyan.cgColor, plasmaViolet.cgColor]
    }
    static var accentGradientPair: [CGColor] {
        [neonMagenta.cgColor, emberOrange.cgColor]
    }
    static var successGradientPair: [CGColor] {
        [auroraGreen.cgColor, UIColor(hex: "#00C853").cgColor]
    }

    // MARK: - Divider & Border
    static let hairlineBorder     = UIColor.white.withAlphaComponent(0.08)
    static let activeBorder       = electricCyan.withAlphaComponent(0.6)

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
        UINavigationBar.appearance().barStyle = .black
        UINavigationBar.appearance().tintColor = electricCyan

        UITabBar.appearance().barStyle = .black
        UITabBar.appearance().isTranslucent = true
        UITabBar.appearance().backgroundColor = voidSurface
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
