//
//  DimensionAnchors.swift
//  Cascading
//
//  Layout constants that adapt to screen size (iPhone + iPad).
//

import UIKit

enum DimensionAnchors {

    // MARK: - Reference dimensions (iPhone 12/13/14 Pro as baseline = 390w)
    static var viewportWidth: CGFloat { UIScreen.main.bounds.width }
    static var viewportHeight: CGFloat { UIScreen.main.bounds.height }

    static var scaleFactor: CGFloat {
        min(viewportWidth / 390.0, 1.35)
    }

    static var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    // MARK: - Content clamping for iPad
    static var maximumContentSpan: CGFloat {
        isPad ? 500.0 : viewportWidth
    }

    static var contentHorizontalInset: CGFloat {
        max((viewportWidth - maximumContentSpan) / 2, 0)
    }

    // MARK: - Spacing scale
    static var microSpacing:  CGFloat { 4 * scaleFactor }
    static var tinySpacing:   CGFloat { 8 * scaleFactor }
    static var petiteSpacing: CGFloat { 12 * scaleFactor }
    static var baseSpacing:   CGFloat { 16 * scaleFactor }
    static var mediumSpacing: CGFloat { 20 * scaleFactor }
    static var ampleSpacing:  CGFloat { 24 * scaleFactor }
    static var generousSpacing: CGFloat { 32 * scaleFactor }
    static var vastSpacing:   CGFloat { 48 * scaleFactor }

    // MARK: - Corner radius
    static var subtleRadius:  CGFloat { 6 * scaleFactor }
    static var standardRadius: CGFloat { 12 * scaleFactor }
    static var pronouncedRadius: CGFloat { 16 * scaleFactor }
    static var pillRadius:    CGFloat { 24 * scaleFactor }

    // MARK: - Button sizing
    static var primaryButtonHeight: CGFloat { 52 * scaleFactor }
    static var compactButtonHeight: CGFloat { 40 * scaleFactor }
    static var iconButtonSize: CGFloat { 44 * scaleFactor }

    // MARK: - TabBar
    static var tabBarHeight: CGFloat { isPad ? 80 : 70 }
    static var tabBarInset: CGFloat { isPad ? 16 : 8 }

    // MARK: - Grid
    static func latticeCellSize(columns: Int) -> CGFloat {
        let availableSpan = maximumContentSpan - ampleSpacing * 2
        let cellSpan = (availableSpan - CGFloat(columns + 1) * microSpacing) / CGFloat(columns)
        return min(cellSpan, 62 * scaleFactor)
    }

    // MARK: - Safe area helpers
    static var safeAreaBottomOffset: CGFloat {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return 34 }
        return window.safeAreaInsets.bottom
    }

    static var safeAreaTopOffset: CGFloat {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return 44 }
        return window.safeAreaInsets.top
    }
}
