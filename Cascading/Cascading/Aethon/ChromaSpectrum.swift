//
//  ChromaSpectrum.swift
//  Cascading
//
//  Centralized color palette — warm neutral / organic green aesthetic.
//

import UIKit

enum ChromaSpectrum {

    // MARK: - Background Layer
    static let abyssBackground    = UIColor(hex: "#F7F5F0")
    static let voidSurface        = UIColor(hex: "#EFEDE7")
    static let deepCardBackground = UIColor(hex: "#FFFFFF")
    static let translucentPanel   = UIColor(hex: "#FFFFFF").withAlphaComponent(0.90)

    // MARK: - Primary Accent Hues
    static let electricCyan       = UIColor(hex: "#3D7A5F")   // sage green (replaces cyan)
    static let plasmaViolet       = UIColor(hex: "#5C6E7A")   // slate blue-grey
    static let neonMagenta        = UIColor(hex: "#C0614A")   // terracotta
    static let auroraGreen        = UIColor(hex: "#4A8C6F")   // forest green
    static let solarFlare         = UIColor(hex: "#C8922A")   // amber
    static let emberOrange        = UIColor(hex: "#D4724A")   // warm sienna

    // MARK: - Text
    static let primaryText        = UIColor(hex: "#1C2B22")
    static let subduedText        = UIColor(hex: "#7A8A80")
    static let accentText         = UIColor(hex: "#3D7A5F")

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
        [UIColor(hex: "#3D7A5F").cgColor, UIColor(hex: "#4A8C6F").cgColor]
    }
    static var accentGradientPair: [CGColor] {
        [UIColor(hex: "#C0614A").cgColor, UIColor(hex: "#D4724A").cgColor]
    }
    static var successGradientPair: [CGColor] {
        [UIColor(hex: "#4A8C6F").cgColor, UIColor(hex: "#3D7A5F").cgColor]
    }

    // MARK: - Divider & Border
    static let hairlineBorder     = UIColor(hex: "#1C2B22").withAlphaComponent(0.10)
    static let activeBorder       = UIColor(hex: "#3D7A5F").withAlphaComponent(0.55)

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
