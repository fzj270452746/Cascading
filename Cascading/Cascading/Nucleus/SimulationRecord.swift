//
//  SimulationRecord.swift
//  Cascading
//
//  Historical record of a completed simulation run.
//

import Foundation

struct SimulationRecord: Codable, Identifiable {
    let id: UUID
    let createdAt: Date
    let projectName: String?
    let configuration: ParameterManifest
    let metrics: MetricsManifest

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        projectName: String? = nil,
        configuration: ParameterManifest,
        metrics: MetricsManifest
    ) {
        self.id = id
        self.createdAt = createdAt
        self.projectName = projectName
        self.configuration = configuration
        self.metrics = metrics
    }
}
