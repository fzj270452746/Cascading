//
//  MetricsManifest.swift
//  Cascading
//
//  Aggregated statistics computed from a batch of torrent outcomes.
//

import Foundation

struct MetricsManifest: Codable {
    let totalIterations: Int
    let baseWagerAmount: Double
    let aggregatePrize: Double
    let meanTorrentLength: Double
    let peakTorrentLength: Int
    let burstFrequency: Double
    let largeCascadeFrequency: Double
    let detonationIndex: Double
    let torrentReturnRatio: Double
    let chainLengthDistribution: [Int: Double]
    let cascadePrizeContribution: Double
    let meanAmplification: Double
    let peakSingleIterationPrize: Double
    let representativeAmplificationSequence: [Int]

    var formattedReturnRatio: String {
        String(format: "%.2f%%", torrentReturnRatio * 100)
    }

    var formattedBurstFrequency: String {
        String(format: "%.1f%%", burstFrequency * 100)
    }

    var formattedLargeCascadeRate: String {
        String(format: "%.1f%%", largeCascadeFrequency * 100)
    }

    var formattedMeanTorrentLength: String {
        String(format: "%.2f", meanTorrentLength)
    }

    var tieredDistribution: ChainTierPartition {
        let shortProb = (chainLengthDistribution[1] ?? 0) + (chainLengthDistribution[2] ?? 0)
        let midProb = (chainLengthDistribution[3] ?? 0) + (chainLengthDistribution[4] ?? 0) + (chainLengthDistribution[5] ?? 0)
        let longProb = chainLengthDistribution.filter { $0.key >= 6 }.reduce(0) { $0 + $1.value }
        return ChainTierPartition(fleeting: shortProb, moderate: midProb, prolonged: longProb)
    }
}

struct ChainTierPartition {
    let fleeting: Double
    let moderate: Double
    let prolonged: Double
}
