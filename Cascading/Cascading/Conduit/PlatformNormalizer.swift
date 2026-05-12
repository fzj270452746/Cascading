//
//  PlatformNormalizer.swift
//  Cascading
//
//  Adapts layout and behavior between iPhone and iPad form factors.
//

import UIKit

final class PlatformNormalizer {

    static let shared = PlatformNormalizer()

    var idiom: UIUserInterfaceIdiom {
        UIDevice.current.userInterfaceIdiom
    }

    var isPad: Bool { idiom == .pad }
    var isPhone: Bool { idiom == .phone }

    func clampContentSpan(_ proposed: CGFloat) -> CGFloat {
        isPad ? min(proposed, 500) : proposed
    }

    func horizontalInset(for totalSpan: CGFloat) -> CGFloat {
        let clamped = clampContentSpan(totalSpan)
        return max((totalSpan - clamped) / 2, DimensionAnchors.ampleSpacing)
    }

    func columnCount(for target: CGFloat, minimumCellSpan: CGFloat, spacing: CGFloat) -> Int {
        let available = clampContentSpan(target) - horizontalInset(for: target) * 2
        return max(3, Int(available / (minimumCellSpan + spacing)))
    }
}
