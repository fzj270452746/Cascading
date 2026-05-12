//
//  ProjectRepository.swift
//  Cascading
//
//  Disk-backed repository for saved simulation projects.
//

import Foundation

final class ProjectRepository {

    static let shared = ProjectRepository()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private lazy var projectsDirectory: URL? = {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("com.cascading.projects", isDirectory: true)
    }()

    private init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        ensureDirectoryExists()
    }

    func fetchProjects() -> [SimulationProject] {
        guard let directory = projectsDirectory,
              let urls = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return []
        }

        return urls
            .filter { $0.pathExtension == "json" }
            .compactMap { try? Data(contentsOf: $0) }
            .compactMap { try? decoder.decode(SimulationProject.self, from: $0) }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    @discardableResult
    func saveProject(name: String, configuration: ParameterManifest, latestMetrics: MetricsManifest?) -> SimulationProject? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let project = SimulationProject(
            name: trimmed,
            configuration: configuration,
            latestMetrics: latestMetrics
        )
        return persist(project)
    }

    @discardableResult
    func updateProject(_ project: SimulationProject) -> SimulationProject? {
        let refreshed = SimulationProject(
            id: project.id,
            name: project.name,
            createdAt: project.createdAt,
            updatedAt: Date(),
            configuration: project.configuration,
            latestMetrics: project.latestMetrics
        )
        return persist(refreshed)
    }

    func deleteProject(id: UUID) {
        guard let url = urlForProject(id: id) else { return }
        try? fileManager.removeItem(at: url)
    }

    private func persist(_ project: SimulationProject) -> SimulationProject? {
        guard let url = urlForProject(id: project.id),
              let data = try? encoder.encode(project) else { return nil }
        try? data.write(to: url, options: .atomic)
        return project
    }

    private func ensureDirectoryExists() {
        guard let directory = projectsDirectory else { return }
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private func urlForProject(id: UUID) -> URL? {
        projectsDirectory?.appendingPathComponent("\(id.uuidString).json")
    }
}
