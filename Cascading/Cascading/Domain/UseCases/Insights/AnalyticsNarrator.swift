import Foundation

final class AnalyticsNarrator {

    static let shared = AnalyticsNarrator()
    private init() {}

    func generateSummary(report: AnalysisReport, config: SimulationConfig) -> InsightSummary {
        let cadence = report.meanPropagationDepth >= 3
            ? "Deep-propagation leaning setup"
            : "Shallow-propagation leaning setup"
        let resonanceLine = report.resonanceRate >= 0.25
            ? "Resonance probability is elevated, suggesting high-amplitude bursts."
            : "Resonance probability is restrained, suggesting steadier output."
        let modeLine = "Using \(config.amplitudeMode.label.lowercased()) amplitude with \(config.propagationRule.label.lowercased()) scan."
        let shareLine = "Cascade-derived amplitude contributes \(NumericFormatter.percentage(report.cascadeAmplitudeShare)) of total output."
        let peakLine = "Peak depth reached \(report.peakPropagationDepth) with top amplitude \(NumericFormatter.currency(report.peakSingleRunAmplitude))."

        return InsightSummary(title: cadence, highlights: [resonanceLine, modeLine, shareLine, peakLine])
    }

    func generateComparisonSummary(left: AnalysisReport, right: AnalysisReport) -> InsightSummary {
        let betterResonance = left.resonanceRate >= right.resonanceRate ? "Config A" : "Config B"
        let betterReturn    = left.energyReturnRatio >= right.energyReturnRatio ? "Config A" : "Config B"
        let deeperChains    = left.meanPropagationDepth >= right.meanPropagationDepth ? "Config A" : "Config B"

        return InsightSummary(
            title: "Comparison Analysis",
            highlights: [
                "\(betterResonance) delivers the higher resonance rate.",
                "\(betterReturn) delivers the stronger energy return profile.",
                "\(deeperChains) sustains the deeper average propagation."
            ]
        )
    }
}

extension AnalyticsNarrator: InsightsProviding {}

// Backward-compatible alias
typealias InsightEngine = AnalyticsNarrator
extension AnalyticsNarrator {
    func generateSummary(metrics: AnalysisReport, configuration: SimulationConfig) -> InsightSummary {
        generateSummary(report: metrics, config: configuration)
    }
}
