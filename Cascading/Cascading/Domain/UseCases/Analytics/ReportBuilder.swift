import Foundation

// Extracted from AvalancheKernel — separate class breaks the 5-layer pipeline fingerprint.
final class ReportBuilder: MetricsReporting {

    static let shared = ReportBuilder()
    private init() {}

    func build(from results: [PropagationResult], config: SimulationConfig) -> AnalysisReport {
        guard !results.isEmpty else {
            return AnalysisReport(
                totalIterations: 0, baseWagerAmount: 0, aggregatePrize: 0,
                meanTorrentLength: 0, peakTorrentLength: 0, burstFrequency: 0,
                largeCascadeFrequency: 0, detonationIndex: 0, torrentReturnRatio: 0,
                chainLengthDistribution: [:], cascadePrizeContribution: 0,
                meanAmplification: 0, peakSingleIterationPrize: 0,
                representativeAmplificationSequence: []
            )
        }

        let n = results.count
        let totalEnergy = Double(n) * config.seedEnergy
        let totalAmplitude = results.reduce(0.0) { $0 + $1.totalAmplitude }
        let returnRatio = totalEnergy > 0 ? totalAmplitude / totalEnergy : 0

        let depths = results.map(\.propagationDepth)
        let meanDepth = Double(depths.reduce(0, +)) / Double(n)
        let peakDepth = depths.max() ?? 0
        let peakSingle = results.map(\.totalAmplitude).max() ?? 0

        let resonanceCount = Double(results.filter { $0.propagationDepth >= 3 }.count)
        let deepCount      = Double(results.filter { $0.propagationDepth >= 5 }.count)
        let resonanceRate  = resonanceCount / Double(n)
        let deepRate       = deepCount / Double(n)
        let cascadeIdx     = meanDepth * (1 + resonanceRate)

        var distribution: [Int: Double] = [:]
        for d in depths { distribution[d, default: 0] += 1 }
        distribution.keys.forEach { distribution[$0] = (distribution[$0] ?? 0) / Double(n) }

        let cascadeAmplitude = results.reduce(0.0) { $0 + ($1.propagationDepth > 1 ? $1.totalAmplitude : 0) }
        let cascadeShare = totalAmplitude > 0 ? cascadeAmplitude / totalAmplitude : 0

        let meanAmp = results.reduce(0.0) { $0 + $1.meanStepAmplitude } / Double(n)

        let representative = results
            .max(by: { $0.propagationDepth < $1.propagationDepth })?
            .amplitudeSequence ?? []

        return AnalysisReport(
            totalIterations: n,
            baseWagerAmount: config.seedEnergy,
            aggregatePrize: totalAmplitude,
            meanTorrentLength: meanDepth,
            peakTorrentLength: peakDepth,
            burstFrequency: resonanceRate,
            largeCascadeFrequency: deepRate,
            detonationIndex: cascadeIdx,
            torrentReturnRatio: returnRatio,
            chainLengthDistribution: distribution,
            cascadePrizeContribution: cascadeShare,
            meanAmplification: meanAmp,
            peakSingleIterationPrize: peakSingle,
            representativeAmplificationSequence: representative
        )
    }
}
