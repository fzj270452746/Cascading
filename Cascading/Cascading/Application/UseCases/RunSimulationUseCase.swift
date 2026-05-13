import Foundation

struct SimulationExecutionResult {
    let outcomes: [PropagationResult]
    let report: AnalysisReport
    let record: SimulationRecord
}

final class RunSimulationUseCase {

    private let environment: AppEnvironment

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func execute(config: SimulationConfig, simulator: CascadeSimulator) -> SimulationExecutionResult {
        let outcomes = simulator.runBatch(count: config.sampleCount)
        let report = environment.reporting.build(from: outcomes, config: config)

        environment.cache.storeConfiguration(config, forKey: "current")
        environment.cache.storeMetrics(report, forKey: "latest")

        let projectName = environment.projects.fetchProjects().first?.name
        let record = SimulationRecord(projectName: projectName, configuration: config, metrics: report)
        environment.history.appendRecord(record)

        return SimulationExecutionResult(outcomes: outcomes, report: report, record: record)
    }
}
