import Foundation

final class SimulationCache: SimulationCaching {

    static let shared = SimulationCache()

    private let fileCoordinator = FileManager.default
    private var memoryCache = NSCache<NSString, CachePayload>()
    private let ioQueue = DispatchQueue(label: "com.cascading.simulation-cache.io", qos: .utility)
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private lazy var cacheDirectory: URL? = {
        fileCoordinator.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent("com.fieldmodel.cache")
    }()

    private init() {
        memoryCache.countLimit = 5
        switch ensureCacheDirectoryResult() {
        case .success:
            break
        case .failure(let error):
            DataLayerLogger.error("SimulationCache init failed: \(error.description)")
        }
    }

    func storeMetrics(_ metrics: AnalysisReport, forKey key: String) {
        let payload = CachePayload(metrics: metrics)
        memoryCache.setObject(payload, forKey: key as NSString)
        guard let dir = cacheDirectory else { return }
        let url = dir.appendingPathComponent("\(key).json")

        ioQueue.async {
            do {
                let data = try self.encoder.encode(metrics)
                try data.write(to: url, options: .atomic)
            } catch {
                DataLayerLogger.error("SimulationCache storeMetrics failed for key=\(key): \(error.localizedDescription)")
            }
        }
    }

    func retrieveMetrics(forKey key: String) -> AnalysisReport? {
        if let payload = memoryCache.object(forKey: key as NSString) {
            return payload.metrics
        }
        guard let dir = cacheDirectory else { return nil }
        let url = dir.appendingPathComponent("\(key).json")
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            return nil
        }

        let metrics: AnalysisReport
        do {
            metrics = try decoder.decode(AnalysisReport.self, from: data)
        } catch {
            DataLayerLogger.error("SimulationCache retrieveMetrics decode failed for key=\(key): \(error.localizedDescription)")
            return nil
        }
        let payload = CachePayload(metrics: metrics)
        memoryCache.setObject(payload, forKey: key as NSString)
        return metrics
    }

    func storeConfiguration(_ config: SimulationConfig, forKey key: String) {
        guard let dir = cacheDirectory else { return }
        let url = dir.appendingPathComponent("config_\(key).json")

        ioQueue.async {
            do {
                let data = try self.encoder.encode(config)
                try data.write(to: url, options: .atomic)
            } catch {
                DataLayerLogger.error("SimulationCache storeConfiguration failed for key=\(key): \(error.localizedDescription)")
            }
        }
    }

    func retrieveConfiguration(forKey key: String) -> SimulationConfig? {
        guard let dir = cacheDirectory else { return nil }
        let url = dir.appendingPathComponent("config_\(key).json")
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            return nil
        }

        let config: SimulationConfig
        do {
            config = try decoder.decode(SimulationConfig.self, from: data)
        } catch {
            DataLayerLogger.error("SimulationCache retrieveConfiguration decode failed for key=\(key): \(error.localizedDescription)")
            return nil
        }
        return config
    }

    func purgeAll() {
        memoryCache.removeAllObjects()
        switch purgeAllResult() {
        case .success:
            DataLayerLogger.debug("SimulationCache purged")
        case .failure(let error):
            DataLayerLogger.error("SimulationCache purgeAll failed: \(error.description)")
        }
    }

    private func ensureCacheDirectoryResult() -> Result<Void, DataLayerError> {
        guard let dir = cacheDirectory else {
            return .failure(.invalidStoragePath(name: "cacheDirectory"))
        }

        do {
            try fileCoordinator.createDirectory(at: dir, withIntermediateDirectories: true)
            return .success(())
        } catch {
            return .failure(.directoryCreateFailed(name: "cacheDirectory", underlying: error))
        }
    }

    private func purgeAllResult() -> Result<Void, DataLayerError> {
        guard let dir = cacheDirectory else {
            return .failure(.invalidStoragePath(name: "cacheDirectory"))
        }

        do {
            if fileCoordinator.fileExists(atPath: dir.path) {
                try fileCoordinator.removeItem(at: dir)
            }
            try fileCoordinator.createDirectory(at: dir, withIntermediateDirectories: true)
            return .success(())
        } catch {
            return .failure(.directoryCreateFailed(name: "cacheDirectory.reset", underlying: error))
        }
    }
}

private final class CachePayload {
    let metrics: AnalysisReport
    init(metrics: AnalysisReport) { self.metrics = metrics }
}
