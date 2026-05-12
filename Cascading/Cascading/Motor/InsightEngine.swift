//
//  InsightEngine.swift
//  Cascading
//
//  Generates user-facing narrative summaries from simulation metrics.
//

import Foundation

final class InsightEngine {

    static let shared = InsightEngine()

    private init() {}

    func generateSummary(metrics: MetricsManifest, configuration: ParameterManifest) -> InsightSummary {
        let cadence = metrics.meanTorrentLength >= 3 ? "Long-chain leaning setup" : "Short-cycle leaning setup"
        let burstLine = metrics.burstFrequency >= 0.25
            ? "Burst probability is elevated, suggesting a more explosive player experience."
            : "Burst probability is restrained, suggesting steadier but less explosive outcomes."
        let multiplierLine = "Using \(configuration.amplificationKind.descriptor.lowercased()) amplification with \(configuration.eliminationRule.descriptor.lowercased()) resolution."
        let contributionLine = "Cascade-derived value contributes \(NumericFormatter.percentage(metrics.cascadePrizeContribution)) of total prize output."
        let ceilingLine = "Peak chain reached \(metrics.peakTorrentLength) with a top win of \(NumericFormatter.currency(metrics.peakSingleIterationPrize))."

        return InsightSummary(
            title: cadence,
            highlights: [burstLine, multiplierLine, contributionLine, ceilingLine]
        )
    }

    func generateComparisonSummary(left: MetricsManifest, right: MetricsManifest) -> InsightSummary {
        let betterBurst = left.burstFrequency >= right.burstFrequency ? "Config A" : "Config B"
        let betterRTP = left.torrentReturnRatio >= right.torrentReturnRatio ? "Config A" : "Config B"
        let longerChains = left.meanTorrentLength >= right.meanTorrentLength ? "Config A" : "Config B"

        return InsightSummary(
            title: "Comparison Insight",
            highlights: [
                "\(betterBurst) delivers the higher burst rate.",
                "\(betterRTP) delivers the stronger RTP profile.",
                "\(longerChains) sustains the longer average chain length."
            ]
        )
    }
}
