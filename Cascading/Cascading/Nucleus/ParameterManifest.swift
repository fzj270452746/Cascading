//
//  ParameterManifest.swift
//  Cascading
//
//  Configuration parameters for the cascade simulation.
//

import Foundation

struct ParameterManifest: Codable {
    var columnSpan: Int = 5
    var rowDepth: Int = 6
    var iterationCount: Int = 10_000
    var baseWager: Double = 1.0
    var eliminationRule: EliminationRule = .lineBased
    var replenishMode: ReplenishMode = .overheadDrop
    var amplificationKind: AmplificationKind = .progressive
    var glyphOccurrenceWeights: [GlyphToken: Double] = [:]
    var maximumTorrentDepth: Int = 20

    init() {
        glyphOccurrenceWeights = [
            .ceruleanOrb: 0.30,
            .vermilionPrism: 0.22,
            .jadeTotem: 0.18,
            .goldenSigil: 0.12,
            .amethystCrown: 0.08,
            .rubyStar: 0.05,
            .sapphireCube: 0.03,
            .emeraldSpire: 0.02
        ]
    }

    func validate() -> Bool {
        columnSpan >= 3 && columnSpan <= 8 &&
        rowDepth >= 3 && rowDepth <= 10 &&
        iterationCount >= 100 && iterationCount <= 1_000_000 &&
        baseWager > 0 &&
        maximumTorrentDepth >= 1 && maximumTorrentDepth <= 100
    }

    var summaryLine: String {
        "\(columnSpan)x\(rowDepth) · \(eliminationRule.descriptor) · \(amplificationKind.descriptor) · \(NumericFormatter.compactCount(iterationCount)) spins"
    }
}

enum EliminationRule: String, Codable, CaseIterable {
    case lineBased = "Line Pattern"
    case clusterMatch = "Cluster Match"
    case waysToWin = "Ways to Win"

    var descriptor: String { rawValue }
}

enum ReplenishMode: String, Codable, CaseIterable {
    case overheadDrop = "Overhead Drop"
    case stochasticFill = "Stochastic Fill"

    var descriptor: String { rawValue }
}

enum AmplificationKind: String, Codable, CaseIterable {
    case constant = "Fixed Rate"
    case progressive = "Progressive"
    case geometric = "Geometric"

    var descriptor: String { rawValue }

    func multiplier(at chainIndex: Int) -> Int {
        switch self {
        case .constant:    return 1
        case .progressive: return chainIndex + 1
        case .geometric:   return max(1, Int(pow(2.0, Double(chainIndex))))
        }
    }
}
