//
//  GlyphToken.swift
//  Cascading
//
//  Symbol representation for the slot lattice.
//

import UIKit

enum GlyphToken: Int, CaseIterable, Codable {
    case ceruleanOrb = 0
    case vermilionPrism
    case jadeTotem
    case goldenSigil
    case amethystCrown
    case rubyStar
    case sapphireCube
    case emeraldSpire

    var moniker: String {
        switch self {
        case .ceruleanOrb:   return "Cerulean"
        case .vermilionPrism: return "Vermilion"
        case .jadeTotem:     return "Jade"
        case .goldenSigil:    return "Golden"
        case .amethystCrown:  return "Amethyst"
        case .rubyStar:       return "Ruby"
        case .sapphireCube:   return "Sapphire"
        case .emeraldSpire:   return "Emerald"
        }
    }

    var symbolName: String {
        switch self {
        case .ceruleanOrb:    return "circle.fill"
        case .vermilionPrism: return "triangle.fill"
        case .jadeTotem:      return "leaf.fill"
        case .goldenSigil:    return "seal.fill"
        case .amethystCrown:  return "crown.fill"
        case .rubyStar:       return "star.fill"
        case .sapphireCube:   return "cube.fill"
        case .emeraldSpire:   return "diamond.fill"
        }
    }

    var chromaticHue: UIColor {
        switch self {
        case .ceruleanOrb:   return ChromaSpectrum.ceruleanToken
        case .vermilionPrism: return ChromaSpectrum.vermilionToken
        case .jadeTotem:     return ChromaSpectrum.jadeToken
        case .goldenSigil:   return ChromaSpectrum.goldenToken
        case .amethystCrown:  return ChromaSpectrum.amethystToken
        case .rubyStar:       return ChromaSpectrum.rubyToken
        case .sapphireCube:   return ChromaSpectrum.sapphireToken
        case .emeraldSpire:   return ChromaSpectrum.emeraldToken
        }
    }

    var payoutMultiplier: Double {
        switch self {
        case .ceruleanOrb:   return 0.5
        case .vermilionPrism: return 0.8
        case .jadeTotem:     return 1.0
        case .goldenSigil:   return 1.5
        case .amethystCrown:  return 2.0
        case .rubyStar:       return 3.0
        case .sapphireCube:   return 5.0
        case .emeraldSpire:   return 10.0
        }
    }
}
