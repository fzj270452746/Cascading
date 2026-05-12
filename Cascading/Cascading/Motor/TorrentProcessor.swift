//
//  TorrentProcessor.swift
//  Cascading
//
//  Handles symbol removal, gravity-based dropping, and refill.
//

import Foundation

final class TorrentProcessor {

    private let columnSpan: Int
    private let rowDepth: Int
    private let replenishMode: ReplenishMode
    private let latticeGenerator: LatticeGenerator

    init(columnSpan: Int, rowDepth: Int, replenishMode: ReplenishMode, latticeGenerator: LatticeGenerator) {
        self.columnSpan = columnSpan
        self.rowDepth = rowDepth
        self.replenishMode = replenishMode
        self.latticeGenerator = latticeGenerator
    }

    func exciseWinningSymbols(from lattice: inout [[GlyphToken?]], winningClusters: [[(Int, Int)]]) {
        for cluster in winningClusters {
            for (row, col) in cluster {
                lattice[row][col] = nil
            }
        }
    }

    func applyOverheadDrop(to lattice: inout [[GlyphToken?]]) {
        for col in 0..<columnSpan {
            var columnStack: [GlyphToken] = []
            for row in 0..<rowDepth {
                if let glyph = lattice[row][col] {
                    columnStack.append(glyph)
                }
            }
            let emptySlots = rowDepth - columnStack.count
            let supplement = latticeGenerator.spawnSymbols(count: emptySlots)
            for row in 0..<rowDepth {
                if row < emptySlots {
                    lattice[row][col] = supplement[row]
                } else {
                    lattice[row][col] = columnStack[row - emptySlots]
                }
            }
        }
    }

    func applyStochasticFill(to lattice: inout [[GlyphToken?]]) {
        for col in 0..<columnSpan {
            for row in 0..<rowDepth {
                if lattice[row][col] == nil {
                    lattice[row][col] = latticeGenerator.spawnReplacementRow()[col]
                }
            }
        }
    }

    func replenishLattice(_ lattice: inout [[GlyphToken?]]) {
        switch replenishMode {
        case .overheadDrop:   applyOverheadDrop(to: &lattice)
        case .stochasticFill: applyStochasticFill(to: &lattice)
        }
    }

    func unwrapLattice(_ optionalLattice: [[GlyphToken?]]) -> [[GlyphToken]] {
        optionalLattice.map { row in row.map { $0 ?? .ceruleanOrb } }
    }
}
