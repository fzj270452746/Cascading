//
//  SimulationProject.swift
//  Cascading
//
//  Persisted project entity for reusable simulation workspaces.
//

import Foundation

struct SimulationProject: Codable, Identifiable {
    let id: UUID
    var name: String
    let createdAt: Date
    var updatedAt: Date
    var configuration: ParameterManifest
    var latestMetrics: MetricsManifest?

    init(
        id: UUID = UUID(),
        name: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        configuration: ParameterManifest,
        latestMetrics: MetricsManifest? = nil
    ) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.configuration = configuration
        self.latestMetrics = latestMetrics
    }
}
