import Foundation

final class ProjectRepository: ProjectStoring {

    static let shared = ProjectRepository()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let ioQueue = DispatchQueue(label: "com.cascading.project-repository.io", qos: .utility)

    private lazy var projectsDirectory: URL? = {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("com.fieldmodel.projects", isDirectory: true)
    }()

    private init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        ensureDirectoryExists()
    }

    func fetchProjects() -> [SimulationProject] {
        switch fetchProjectsResult() {
        case .success(let projects):
            return projects
        case .failure(let error):
            DataLayerLogger.warning("ProjectRepository fetchProjects fallback to empty: \(error.description)")
            return []
        }
    }

    @discardableResult
    func saveProject(name: String, configuration: SimulationConfig, latestMetrics: AnalysisReport?) -> SimulationProject? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let project = SimulationProject(name: trimmed, configuration: configuration, latestMetrics: latestMetrics)
        return persist(project)
    }

    @discardableResult
    func updateProject(_ project: SimulationProject) -> SimulationProject? {
        let refreshed = SimulationProject(
            id: project.id, name: project.name, createdAt: project.createdAt,
            updatedAt: Date(), configuration: project.configuration, latestMetrics: project.latestMetrics
        )
        return persist(refreshed)
    }

    func deleteProject(id: UUID) {
        guard let url = urlForProject(id: id) else { return }
        ioQueue.async {
            switch self.deleteProjectResult(at: url) {
            case .success:
                break
            case .failure(let error):
                DataLayerLogger.error("ProjectRepository deleteProject failed: \(error.description)")
            }
        }
    }

    private func persist(_ project: SimulationProject) -> SimulationProject? {
        guard let url = urlForProject(id: project.id) else {
            DataLayerLogger.error("ProjectRepository persist failed: invalid path")
            return nil
        }

        switch persistResult(project, url: url) {
        case .success(let persisted):
            return persisted
        case .failure(let error):
            DataLayerLogger.error("ProjectRepository persist failed: \(error.description)")
            return nil
        }
    }

    private func ensureDirectoryExists() {
        switch ensureDirectoryExistsResult() {
        case .success:
            break
        case .failure(let error):
            DataLayerLogger.error("ProjectRepository ensureDirectoryExists failed: \(error.description)")
        }
    }

    private func urlForProject(id: UUID) -> URL? {
        projectsDirectory?.appendingPathComponent("\(id.uuidString).json")
    }

    private func fetchProjectsResult() -> Result<[SimulationProject], DataLayerError> {
        guard let directory = projectsDirectory else {
            return .failure(.invalidStoragePath(name: "projectsDirectory"))
        }

        let urls: [URL]
        do {
            urls = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        } catch {
            return .failure(.directoryListFailed(name: "projectsDirectory", underlying: error))
        }

        let filtered = urls.filter { $0.pathExtension == "json" }
        let projects = filtered.compactMap { decodeProject(from: $0) }
        return .success(projects.sorted { $0.updatedAt > $1.updatedAt })
    }

    private func decodeProject(from fileURL: URL) -> SimulationProject? {
        let data: Data
        do {
            data = try Data(contentsOf: fileURL)
        } catch {
            let stageError = DataLayerError.fileReadFailed(file: fileURL.lastPathComponent, underlying: error)
            DataLayerLogger.error("ProjectRepository decodeProject failed: \(stageError.description)")
            return nil
        }

        do {
            return try decoder.decode(SimulationProject.self, from: data)
        } catch {
            let stageError = DataLayerError.decodeFailed(type: "SimulationProject", underlying: error)
            DataLayerLogger.error("ProjectRepository decodeProject failed: \(stageError.description)")
            return nil
        }
    }

    private func deleteProjectResult(at url: URL) -> Result<Void, DataLayerError> {
        do {
            if fileManager.fileExists(atPath: url.path) {
                try fileManager.removeItem(at: url)
            }
            return .success(())
        } catch {
            return .failure(.fileDeleteFailed(file: url.lastPathComponent, underlying: error))
        }
    }

    private func persistResult(_ project: SimulationProject, url: URL) -> Result<SimulationProject, DataLayerError> {
        let data: Data
        do {
            data = try encoder.encode(project)
        } catch {
            return .failure(.encodeFailed(type: "SimulationProject", underlying: error))
        }

        do {
            try data.write(to: url, options: .atomic)
            return .success(project)
        } catch {
            return .failure(.fileWriteFailed(file: url.lastPathComponent, underlying: error))
        }
    }

    private func ensureDirectoryExistsResult() -> Result<Void, DataLayerError> {
        guard let directory = projectsDirectory else {
            return .failure(.invalidStoragePath(name: "projectsDirectory"))
        }

        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            return .success(())
        } catch {
            return .failure(.directoryCreateFailed(name: "projectsDirectory", underlying: error))
        }
    }
}
