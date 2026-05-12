//
//  SimulationCache.swift
//  Cascading
//
//  Lightweight cache for simulation results and configurations.
//

import Foundation

final class SimulationCache {

    static let shared = SimulationCache()

    private let fileCoordinator = FileManager.default
    private var memoryCache = NSCache<NSString, CachePayload>()

    private lazy var cacheDirectory: URL? = {
        fileCoordinator.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent("com.cascading.simulation")
    }()

    private init() {
        memoryCache.countLimit = 5
        if let dir = cacheDirectory {
            try? fileCoordinator.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    func storeMetrics(_ metrics: MetricsManifest, forKey key: String) {
        let payload = CachePayload(metrics: metrics)
        memoryCache.setObject(payload, forKey: key as NSString)
        guard let dir = cacheDirectory else { return }
        let url = dir.appendingPathComponent("\(key).json")
        if let data = try? JSONEncoder().encode(metrics) {
            try? data.write(to: url)
        }
    }

    func retrieveMetrics(forKey key: String) -> MetricsManifest? {
        if let payload = memoryCache.object(forKey: key as NSString) {
            return payload.metrics
        }
        guard let dir = cacheDirectory else { return nil }
        let url = dir.appendingPathComponent("\(key).json")
        guard let data = try? Data(contentsOf: url),
              let metrics = try? JSONDecoder().decode(MetricsManifest.self, from: data) else { return nil }
        let payload = CachePayload(metrics: metrics)
        memoryCache.setObject(payload, forKey: key as NSString)
        return metrics
    }

    func storeConfiguration(_ config: ParameterManifest, forKey key: String) {
        guard let dir = cacheDirectory else { return }
        let url = dir.appendingPathComponent("config_\(key).json")
        if let data = try? JSONEncoder().encode(config) {
            try? data.write(to: url)
        }
    }

    func retrieveConfiguration(forKey key: String) -> ParameterManifest? {
        guard let dir = cacheDirectory else { return nil }
        let url = dir.appendingPathComponent("config_\(key).json")
        guard let data = try? Data(contentsOf: url),
              let config = try? JSONDecoder().decode(ParameterManifest.self, from: data) else { return nil }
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
    let metrics: MetricsManifest
    init(metrics: MetricsManifest) { self.metrics = metrics }
}
