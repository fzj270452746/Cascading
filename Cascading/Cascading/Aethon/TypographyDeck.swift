//
//  TypographyDeck.swift
//  Cascading
//
//  Typography system with dynamic sizing for accessibility.
//

import UIKit

enum TypographyDeck {

    static func headlineSerif(size: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .heavy)
    }

    static func bodySans(size: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .regular)
    }

    static func numericTabular(size: CGFloat) -> UIFont {
        let descriptor = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .bold).fontDescriptor
        return UIFont(descriptor: descriptor, size: size)
    }

    static func captionMono(size: CGFloat) -> UIFont {
        UIFont.monospacedSystemFont(ofSize: size, weight: .medium)
    }

    // MARK: - Semantic scale
    static let colossalTitle   = headlineSerif(size: 36)
    static let primaryTitle    = headlineSerif(size: 28)
    static let secondaryTitle  = headlineSerif(size: 22)
    static let tertiaryTitle   = headlineSerif(size: 18)

    static let body            = bodySans(size: 15)
    static let bodyLarge       = bodySans(size: 17)
    static let bodySmall       = bodySans(size: 13)

    static let statDisplay     = numericTabular(size: 32)
    static let statMedium      = numericTabular(size: 22)
    static let statSmall       = numericTabular(size: 16)

    static let caption         = captionMono(size: 12)
    static let captionLarge    = captionMono(size: 14)
}
