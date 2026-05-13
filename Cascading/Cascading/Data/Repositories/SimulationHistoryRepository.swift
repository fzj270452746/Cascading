//
//  SimulationHistoryRepository.swift
//  Cascading
//
//  Disk-backed append-only storage for simulation history.
//

import Foundation

final class SimulationHistoryRepository: SimulationHistoryStoring {

    static let shared = SimulationHistoryRepository()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let ioQueue = DispatchQueue(label: "com.cascading.history-repository.io", qos: .utility)

    private lazy var historyURL: URL? = {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("simulation_history.json")
    }()

    private init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func fetchHistory() -> [SimulationRecord] {
        switch fetchHistoryResult() {
        case .success(let records):
            return records
        case .failure(let error):
            DataLayerLogger.warning("SimulationHistoryRepository fetchHistory fallback to empty: \(error.description)")
            return []
        }
    }

    func appendRecord(_ record: SimulationRecord) {
        var records = fetchHistory()
        records.insert(record, at: 0)
        if records.count > 100 {
            records = Array(records.prefix(100))
        }
        persist(records)
    }

    private func persist(_ records: [SimulationRecord]) {
        guard let url = historyURL else {
            DataLayerLogger.error("SimulationHistoryRepository persist failed: invalid path")
            return
        }

        ioQueue.async {
            switch self.persistResult(records, url: url) {
            case .success:
                break
            case .failure(let error):
                DataLayerLogger.error("SimulationHistoryRepository persist failed: \(error.description)")
            }
        }
    }

    private func fetchHistoryResult() -> Result<[SimulationRecord], DataLayerError> {
        guard let url = historyURL else {
            return .failure(.invalidStoragePath(name: "historyURL"))
        }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            return .failure(.fileReadFailed(file: url.lastPathComponent, underlying: error))
        }

        do {
            let records = try decoder.decode([SimulationRecord].self, from: data)
            return .success(records.sorted { $0.createdAt > $1.createdAt })
        } catch {
            return .failure(.decodeFailed(type: "[SimulationRecord]", underlying: error))
        }
    }

    private func persistResult(_ records: [SimulationRecord], url: URL) -> Result<Void, DataLayerError> {
        let data: Data
        do {
            data = try encoder.encode(records)
        } catch {
            return .failure(.encodeFailed(type: "[SimulationRecord]", underlying: error))
        }

        do {
            try data.write(to: url, options: .atomic)
            return .success(())
        } catch {
            return .failure(.fileWriteFailed(file: url.lastPathComponent, underlying: error))
        }
    }
}
