//
//  AvalancheKernel.swift
//  Cascading
//
//  Core simulation engine that drives the cascading avalanche process.
//  Orchestrates lattice generation → detection → removal → refill cycles.
//

import Foundation

final class AvalancheKernel {

    private let parameterManifest: ParameterManifest
    private let bountyDetector: BountyDetector
    private let latticeGenerator: LatticeGenerator
    private let torrentProcessor: TorrentProcessor
    private let amplificationProgression: AmplifierProgression

    init(parameterManifest: ParameterManifest) {
        self.parameterManifest = parameterManifest
        self.bountyDetector = BountyDetector()
        self.latticeGenerator = LatticeGenerator(
            columnSpan: parameterManifest.columnSpan,
            rowDepth: parameterManifest.rowDepth,
            glyphWeights: parameterManifest.glyphOccurrenceWeights
        )
        self.torrentProcessor = TorrentProcessor(
            columnSpan: parameterManifest.columnSpan,
            rowDepth: parameterManifest.rowDepth,
            replenishMode: parameterManifest.replenishMode,
            latticeGenerator: latticeGenerator
        )
        self.amplificationProgression = AmplifierProgression(kind: parameterManifest.amplificationKind)
    }

    func executeBatch(iterationCount: Int? = nil, onProgress: ((Int, Int) -> Void)? = nil) -> [TorrentOutcome] {
        let count = iterationCount ?? parameterManifest.iterationCount
        var outcomes: [TorrentOutcome] = []

        for i in 0..<count {
            let outcome = performSingleIteration()
            outcomes.append(outcome)
            if i % max(count / 20, 1) == 0 || i == count - 1 {
                onProgress?(i + 1, count)
            }
        }

        return outcomes
    }

    func performSingleIteration() -> TorrentOutcome {
        amplificationProgression.reset()

        let initialLattice = latticeGenerator.spawnLattice()
        var operationalLattice = initialLattice.map { $0.map { $0 as GlyphToken? } }

        var totalPrize: Double = 0
        var chainCount: Int = 0
        var chainPrizes: [Double] = []
        var allWinningPositions: [[(Int, Int)]] = []

        let maxDepth = parameterManifest.maximumTorrentDepth

        while chainCount < maxDepth {
            let currentLattice = torrentProcessor.unwrapLattice(operationalLattice)
            let winningClusters = bountyDetector.scanForWinningClusters(
                in: currentLattice,
                rule: parameterManifest.eliminationRule
            )

            guard !winningClusters.isEmpty else { break }

            amplificationProgression.advanceChain()
            chainCount += 1
            allWinningPositions.append(contentsOf: winningClusters)

            let multiplier = amplificationProgression.progressionLog.last ?? 1
            let chainPrize = computePrize(for: winningClusters, lattice: currentLattice, multiplier: multiplier)
            totalPrize += chainPrize
            chainPrizes.append(chainPrize)

            torrentProcessor.exciseWinningSymbols(from: &operationalLattice, winningClusters: winningClusters)
            torrentProcessor.replenishLattice(&operationalLattice)
        }

        let initialEncoded = initialLattice.map { $0.map(\.rawValue) }
        let winningEncoded = allWinningPositions.map { $0.map { $0.0 * parameterManifest.columnSpan + $0.1 } }

        return TorrentOutcome(
            baseWager: parameterManifest.baseWager,
            cumulativePrize: totalPrize,
            torrentChainCount: chainCount,
            amplificationSequence: amplificationProgression.snapshot(),
            chainPrizes: chainPrizes,
            initialLatticeState: initialEncoded,
            winningPositions: winningEncoded
        )
    }

    private func computePrize(for clusters: [[(Int, Int)]], lattice: [[GlyphToken]], multiplier: Int) -> Double {
        var sum: Double = 0
        for cluster in clusters {
            guard let first = cluster.first else { continue }
            let glyph = lattice[first.0][first.1]
            sum += glyph.payoutMultiplier * Double(cluster.count) * Double(multiplier)
        }
        return sum * parameterManifest.baseWager
    }

    func computeMetrics(from outcomes: [TorrentOutcome]) -> MetricsManifest {
        guard !outcomes.isEmpty else {
            return MetricsManifest(
                totalIterations: 0, baseWagerAmount: 0, aggregatePrize: 0,
                meanTorrentLength: 0, peakTorrentLength: 0, burstFrequency: 0,
                largeCascadeFrequency: 0, detonationIndex: 0, torrentReturnRatio: 0,
                chainLengthDistribution: [:], cascadePrizeContribution: 0,
                meanAmplification: 0, peakSingleIterationPrize: 0,
                representativeAmplificationSequence: []
            )
        }

        let totalIterations = outcomes.count
        let baseWager = parameterManifest.baseWager
        let totalWagered = Double(totalIterations) * baseWager
        let aggregatePrize = outcomes.reduce(0.0) { $0 + $1.cumulativePrize }
        let torrentReturnRatio = totalWagered > 0 ? aggregatePrize / totalWagered : 0

        let chainLengths = outcomes.map(\.torrentChainCount)
        let meanTorrentLength = Double(chainLengths.reduce(0, +)) / Double(totalIterations)
        let peakTorrentLength = chainLengths.max() ?? 0
        let peakSingleIterationPrize = outcomes.map(\.cumulativePrize).max() ?? 0

        let burstCount = Double(outcomes.filter { $0.torrentChainCount >= 3 }.count)
        let largeCascadeCount = Double(outcomes.filter { $0.torrentChainCount >= 5 }.count)
        let burstFrequency = burstCount / Double(totalIterations)
        let largeCascadeFrequency = largeCascadeCount / Double(totalIterations)

        let detonationIndex = meanTorrentLength * (1 + burstFrequency)

        // Chain length distribution
        var distribution: [Int: Double] = [:]
        for length in chainLengths {
            distribution[length, default: 0] += 1
        }
        for key in distribution.keys {
            distribution[key] = (distribution[key] ?? 0) / Double(totalIterations)
        }

        let cascadePrizeContribution = outcomes.reduce(0.0) { acc, o in
            acc + (o.torrentChainCount > 1 ? o.cumulativePrize : 0)
        }
        let cascadePrizeRatio = aggregatePrize > 0 ? cascadePrizeContribution / aggregatePrize : 0

        let meanAmplification = outcomes.reduce(0.0) { $0 + $1.meanChainMultiplier } / Double(totalIterations)

        // Pick the amplification sequence from the spin with the longest chain as representative
        let representativeSequence = outcomes
            .max(by: { $0.torrentChainCount < $1.torrentChainCount })?
            .amplificationSequence ?? []

        return MetricsManifest(
            totalIterations: totalIterations,
            baseWagerAmount: baseWager,
            aggregatePrize: aggregatePrize,
            meanTorrentLength: meanTorrentLength,
            peakTorrentLength: peakTorrentLength,
            burstFrequency: burstFrequency,
            largeCascadeFrequency: largeCascadeFrequency,
            detonationIndex: detonationIndex,
            torrentReturnRatio: torrentReturnRatio,
            chainLengthDistribution: distribution,
            cascadePrizeContribution: cascadePrizeRatio,
            meanAmplification: meanAmplification,
            peakSingleIterationPrize: peakSingleIterationPrize,
            representativeAmplificationSequence: representativeSequence
        )
    }
}
