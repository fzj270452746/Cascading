import Foundation

final class SimulationCache {

    static let shared = SimulationCache()

    private let fileCoordinator = FileManager.default
    private var memoryCache = NSCache<NSString, CachePayload>()

    private lazy var cacheDirectory: URL? = {
        fileCoordinator.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent("com.fieldmodel.cache")
    }()

    private init() {
        memoryCache.countLimit = 5
        if let dir = cacheDirectory {
            try? fileCoordinator.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    func storeMetrics(_ metrics: AnalysisReport, forKey key: String) {
        let payload = CachePayload(metrics: metrics)
        memoryCache.setObject(payload, forKey: key as NSString)
        guard let dir = cacheDirectory else { return }
        let url = dir.appendingPathComponent("\(key).json")
        if let data = try? JSONEncoder().encode(metrics) {
            try? data.write(to: url)
        }
    }

    func retrieveMetrics(forKey key: String) -> AnalysisReport? {
        if let payload = memoryCache.object(forKey: key as NSString) {
            return payload.metrics
        }
        guard let dir = cacheDirectory else { return nil }
        let url = dir.appendingPathComponent("\(key).json")
        guard let data = try? Data(contentsOf: url),
              let metrics = try? JSONDecoder().decode(AnalysisReport.self, from: data) else { return nil }
        let payload = CachePayload(metrics: metrics)
        memoryCache.setObject(payload, forKey: key as NSString)
        return metrics
    }

    func storeConfiguration(_ config: SimulationConfig, forKey key: String) {
        guard let dir = cacheDirectory else { return }
        let url = dir.appendingPathComponent("config_\(key).json")
        if let data = try? JSONEncoder().encode(config) {
            try? data.write(to: url)
        }
    }

    func retrieveConfiguration(forKey key: String) -> SimulationConfig? {
        guard let dir = cacheDirectory else { return nil }
        let url = dir.appendingPathComponent("config_\(key).json")
        guard let data = try? Data(contentsOf: url),
              let config = try? JSONDecoder().decode(SimulationConfig.self, from: data) else { return nil }
        return config
    }

    func purgeAll() {
        memoryCache.removeAllObjects()
        guard let dir = cacheDirectory else { return }
        try? fileCoordinator.removeItem(at: dir)
        try? fileCoordinator.createDirectory(at: dir, withIntermediateDirectories: true)
    }
}

private final class CachePayload {
    let metrics: AnalysisReport
    init(metrics: AnalysisReport) { self.metrics = metrics }
}
