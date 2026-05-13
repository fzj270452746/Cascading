import Foundation

struct WorkspaceSnapshot {
    let projects: [SimulationProject]
    let history: [SimulationRecord]
    let latestInsight: InsightSummary?
}

struct LatestRunSelection {
    let configuration: SimulationConfig
    let metrics: AnalysisReport
}

final class WorkspaceLibraryUseCase {

    private let environment: AppEnvironment

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func snapshot() -> WorkspaceSnapshot {
        let projects = environment.projects.fetchProjects()
        let history = environment.history.fetchHistory()

        let insight: InsightSummary?
        if let metrics = environment.cache.retrieveMetrics(forKey: "latest") {
            let configuration = environment.cache.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
            insight = environment.insights.generateSummary(metrics: metrics, configuration: configuration)
        } else {
            insight = nil
        }

        return WorkspaceSnapshot(projects: projects, history: history, latestInsight: insight)
    }

    @discardableResult
    func saveCurrentProject(defaultNamePrefix: String = "Workspace") -> SimulationProject? {
        let configuration = environment.cache.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
        let metrics = environment.cache.retrieveMetrics(forKey: "latest")
        let count = environment.projects.fetchProjects().count + 1
        let name = "\(defaultNamePrefix) \(count)"
        return environment.projects.saveProject(name: name, configuration: configuration, latestMetrics: metrics)
    }

    func latestRunPayload() -> LatestRunSelection? {
        guard let metrics = environment.cache.retrieveMetrics(forKey: "latest") else { return nil }
        let configuration = environment.cache.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
        return LatestRunSelection(configuration: configuration, metrics: metrics)
    }
}
