import Foundation

struct SimulationRecord: Codable, Identifiable {
    let id: UUID
    let createdAt: Date
    let projectName: String?
    let configuration: SimulationConfig
    let metrics: AnalysisReport

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        projectName: String? = nil,
        configuration: SimulationConfig,
        metrics: AnalysisReport
    ) {
        self.id = id
        self.createdAt = createdAt
        self.projectName = projectName
        self.configuration = configuration
        self.metrics = metrics
    }
}
