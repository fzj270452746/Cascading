import Foundation
import UIKit

protocol SimulationCaching {
    func storeMetrics(_ metrics: AnalysisReport, forKey key: String)
    func retrieveMetrics(forKey key: String) -> AnalysisReport?
    func storeConfiguration(_ config: SimulationConfig, forKey key: String)
    func retrieveConfiguration(forKey key: String) -> SimulationConfig?
}

protocol ProjectStoring {
    func fetchProjects() -> [SimulationProject]
    @discardableResult
    func saveProject(name: String, configuration: SimulationConfig, latestMetrics: AnalysisReport?) -> SimulationProject?
}

protocol SimulationHistoryStoring {
    func fetchHistory() -> [SimulationRecord]
    func appendRecord(_ record: SimulationRecord)
}

protocol InsightsProviding {
    func generateSummary(metrics: AnalysisReport, configuration: SimulationConfig) -> InsightSummary
    func generateComparisonSummary(left: AnalysisReport, right: AnalysisReport) -> InsightSummary
}

protocol MetricsReporting {
    func build(from results: [PropagationResult], config: SimulationConfig) -> AnalysisReport
}

protocol RunExporting {
    func exportLatestRun(configuration: SimulationConfig, metrics: AnalysisReport, kind: ExportService.ExportKind) -> URL?
    func presentShareSheet(from controller: UIViewController, url: URL)
}

protocol NetworkReachabilityMonitoring {
    func start(_ callback: @escaping (Bool) -> Void)
    func stop()
}

struct AppEnvironment {
    let cache: SimulationCaching
    let projects: ProjectStoring
    let history: SimulationHistoryStoring
    let insights: InsightsProviding
    let reporting: MetricsReporting
    let exporting: RunExporting
    let networkReachability: NetworkReachabilityMonitoring

    static let `default` = AppEnvironment(
        cache: SimulationCache.shared,
        projects: ProjectRepository.shared,
        history: SimulationHistoryRepository.shared,
        insights: InsightEngine.shared,
        reporting: ReportBuilder.shared,
        exporting: ExportService.shared,
        networkReachability: NetworkReachabilityService.shared
    )
}
