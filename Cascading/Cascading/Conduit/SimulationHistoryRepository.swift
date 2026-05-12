//
//  SimulationHistoryRepository.swift
//  Cascading
//
//  Disk-backed append-only storage for simulation history.
//

import Foundation

final class SimulationHistoryRepository {

    static let shared = SimulationHistoryRepository()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private lazy var historyURL: URL? = {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("simulation_history.json")
    }()

    private init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func fetchHistory() -> [SimulationRecord] {
        guard let url = historyURL,
              let data = try? Data(contentsOf: url),
              let records = try? decoder.decode([SimulationRecord].self, from: data) else {
            return []
        }
        return records.sorted { $0.createdAt > $1.createdAt }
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
        guard let url = historyURL,
              let data = try? encoder.encode(records) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
