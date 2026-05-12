//
//  TorrentOutcome.swift
//  Cascading
//
//  The result of a single cascade simulation round (one spin).
//

import Foundation

struct TorrentOutcome: Codable {
    let baseWager: Double
    let cumulativePrize: Double
    let torrentChainCount: Int
    let amplificationSequence: [Int]
    let chainPrizes: [Double]
    let initialLatticeState: [[Int]]
    let winningPositions: [[Int]]

    var meanChainMultiplier: Double {
        guard !amplificationSequence.isEmpty else { return 1.0 }
        return Double(amplificationSequence.reduce(0, +)) / Double(amplificationSequence.count)
    }

    var peakChainMultiplier: Int {
        amplificationSequence.max() ?? 1
    }
}
