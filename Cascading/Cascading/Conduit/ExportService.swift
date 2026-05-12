//
//  ExportService.swift
//  Cascading
//
//  Generates JSON and CSV exports for current simulation data.
//

import UIKit

final class ExportService {

    enum ExportKind {
        case json
        case csv
    }

    static let shared = ExportService()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()

    private init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func exportLatestRun(configuration: ParameterManifest, metrics: MetricsManifest, kind: ExportKind) -> URL? {
        let insight = InsightEngine.shared.generateSummary(metrics: metrics, configuration: configuration)
        switch kind {
        case .json:
            let payload = LatestRunExportPayload(configuration: configuration, metrics: metrics, insight: insight, exportedAt: Date())
            guard let data = try? encoder.encode(payload) else { return nil }
            return write(data: data, fileName: "cascading-latest-run.json")
        case .csv:
            let csv = makeCSV(configuration: configuration, metrics: metrics, insight: insight)
            guard let data = csv.data(using: .utf8) else { return nil }
            return write(data: data, fileName: "cascading-latest-run.csv")
        }
    }

    func presentShareSheet(from controller: UIViewController, url: URL) {
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = CGRect(x: controller.view.bounds.midX, y: controller.view.bounds.midY, width: 1, height: 1)
        }
        controller.present(activity, animated: true)
    }

    private func write(data: Data, fileName: String) -> URL? {
        let directory = fileManager.temporaryDirectory.appendingPathComponent("cascading-exports", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(fileName)
        try? data.write(to: url, options: .atomic)
        return url
    }

    private func makeCSV(configuration: ParameterManifest, metrics: MetricsManifest, insight: InsightSummary) -> String {
        let rows: [(String, String)] = [
            ("project_configuration", configuration.summaryLine),
            ("iterations", "\(metrics.totalIterations)"),
            ("avg_chain", metrics.formattedMeanTorrentLength),
            ("burst_rate", metrics.formattedBurstFrequency),
            ("large_cascade_rate", metrics.formattedLargeCascadeRate),
            ("peak_chain", "\(metrics.peakTorrentLength)"),
            ("peak_win", NumericFormatter.currency(metrics.peakSingleIterationPrize)),
            ("rtp", metrics.formattedReturnRatio),
            ("cascade_contribution", NumericFormatter.percentage(metrics.cascadePrizeContribution)),
            ("insight_title", insight.title),
            ("insight_highlights", insight.highlights.joined(separator: " | "))
        ]
        return (["key,value"] + rows.map { "\($0.0),\($0.1.escapedCSVField)" }).joined(separator: "\n")
    }
}

private struct LatestRunExportPayload: Codable {
    let configuration: ParameterManifest
    let metrics: MetricsManifest
    let insight: InsightSummary
    let exportedAt: Date
}

private extension String {
    var escapedCSVField: String {
        if contains(",") || contains("\n") || contains("\"") {
            return "\"\(replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return self
    }
}
