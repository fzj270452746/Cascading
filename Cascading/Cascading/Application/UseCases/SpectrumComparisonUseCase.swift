import Foundation

struct SpectrumComparisonResult {
    let metricsA: AnalysisReport
    let metricsB: AnalysisReport
    let insight: InsightSummary
}

final class SpectrumComparisonUseCase {

    private let environment: AppEnvironment

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func currentConfiguration() -> SimulationConfig {
        environment.cache.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
    }

    func compare(configA: SimulationConfig, configB: SimulationConfig) -> SpectrumComparisonResult {
        let kernelA = CascadeSimulator(config: configA)
        let kernelB = CascadeSimulator(config: configB)

        let outcomesA = kernelA.runBatch()
        let outcomesB = kernelB.runBatch()

        let metricsA = environment.reporting.build(from: outcomesA, config: configA)
        let metricsB = environment.reporting.build(from: outcomesB, config: configB)
        let insight = environment.insights.generateComparisonSummary(left: metricsA, right: metricsB)

        return SpectrumComparisonResult(metricsA: metricsA, metricsB: metricsB, insight: insight)
    }
}
