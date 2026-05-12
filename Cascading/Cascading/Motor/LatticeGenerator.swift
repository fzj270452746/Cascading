//
//  LatticeGenerator.swift
//  Cascading
//
//  Generates the initial lattice grid with symbol tokens.
//

import Foundation

final class LatticeGenerator {

    private let columnSpan: Int
    private let rowDepth: Int
    private let glyphWeights: [GlyphToken: Double]
    private var weightedTokens: [(token: GlyphToken, cumulativeWeight: Double)] = []
    private let totalWeight: Double

    init(columnSpan: Int, rowDepth: Int, glyphWeights: [GlyphToken: Double]) {
        self.columnSpan = columnSpan
        self.rowDepth = rowDepth
        self.glyphWeights = glyphWeights.isEmpty
            ? GlyphToken.allCases.reduce(into: [:]) { $0[$1] = 1.0 }
            : glyphWeights
        totalWeight = self.glyphWeights.values.reduce(0, +)

        var cumulative: Double = 0
        weightedTokens = GlyphToken.allCases.compactMap { token in
            guard let weight = self.glyphWeights[token], weight > 0 else { return nil }
            cumulative += weight
            return (token, cumulative)
        }
    }

    func spawnLattice() -> [[GlyphToken]] {
        (0..<rowDepth).map { _ in
            (0..<columnSpan).map { _ in randomGlyph() }
        }
    }

    func spawnReplacementRow() -> [GlyphToken] {
        (0..<columnSpan).map { _ in randomGlyph() }
    }

    func spawnSymbols(count: Int) -> [GlyphToken] {
        (0..<count).map { _ in randomGlyph() }
    }

    private func randomGlyph() -> GlyphToken {
        let point = Double.random(in: 0...totalWeight)
        for (token, cumulative) in weightedTokens {
            if point <= cumulative { return token }
        }
        return weightedTokens.last?.token ?? .ceruleanOrb
    }
}
