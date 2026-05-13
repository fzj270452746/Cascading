import UIKit

enum ParticleVariant: Int, CaseIterable, Codable {
    case alphaNode = 0
    case betaNode
    case gammaNode
    case deltaNode
    case epsilonNode
    case zetaNode
    case etaNode
    case thetaNode

    var label: String {
        switch self {
        case .alphaNode:   return "Alpha"
        case .betaNode:    return "Beta"
        case .gammaNode:   return "Gamma"
        case .deltaNode:   return "Delta"
        case .epsilonNode: return "Epsilon"
        case .zetaNode:    return "Zeta"
        case .etaNode:     return "Eta"
        case .thetaNode:   return "Theta"
        }
    }

    var symbolName: String {
        switch self {
        case .alphaNode:   return "circle.fill"
        case .betaNode:    return "triangle.fill"
        case .gammaNode:   return "leaf.fill"
        case .deltaNode:   return "seal.fill"
        case .epsilonNode: return "crown.fill"
        case .zetaNode:    return "star.fill"
        case .etaNode:     return "cube.fill"
        case .thetaNode:   return "diamond.fill"
        }
    }

    var chromaticHue: UIColor {
        switch self {
        case .alphaNode:   return ChromaSpectrum.ceruleanToken
        case .betaNode:    return ChromaSpectrum.vermilionToken
        case .gammaNode:   return ChromaSpectrum.jadeToken
        case .deltaNode:   return ChromaSpectrum.goldenToken
        case .epsilonNode: return ChromaSpectrum.amethystToken
        case .zetaNode:    return ChromaSpectrum.rubyToken
        case .etaNode:     return ChromaSpectrum.sapphireToken
        case .thetaNode:   return ChromaSpectrum.emeraldToken
        }
    }

    var resonanceWeight: Double {
        switch self {
        case .alphaNode:   return 0.5
        case .betaNode:    return 0.8
        case .gammaNode:   return 1.0
        case .deltaNode:   return 1.5
        case .epsilonNode: return 2.0
        case .zetaNode:    return 3.0
        case .etaNode:     return 5.0
        case .thetaNode:   return 10.0
        }
    }
}

// Backward-compatible alias so existing call sites compile without change.
typealias GlyphToken = ParticleVariant
extension ParticleVariant {
    var moniker: String { label }
    var payoutMultiplier: Double { resonanceWeight }
}
