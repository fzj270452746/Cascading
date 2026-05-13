import Foundation

final class MetricsDashboardUseCase {

    private let environment: AppEnvironment

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func latestMetrics() -> AnalysisReport? {
        environment.cache.retrieveMetrics(forKey: "latest")
    }

    func refreshInsight(for metrics: AnalysisReport) -> InsightSummary {
        let configuration = environment.cache.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
        environment.cache.storeMetrics(metrics, forKey: "latest")
        return environment.insights.generateSummary(metrics: metrics, configuration: configuration)
    }
}
