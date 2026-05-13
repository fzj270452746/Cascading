//
//  ExportService.swift
//  Cascading
//
//  Generates JSON and CSV exports for current simulation data.
//

import UIKit

final class ExportService: RunExporting {

    enum ExportKind {
        case json
        case csv
    }

    static let shared = ExportService()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let insightsProvider: InsightsProviding

    init(insightsProvider: InsightsProviding = InsightEngine.shared) {
        self.insightsProvider = insightsProvider
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func exportLatestRun(configuration: SimulationConfig, metrics: AnalysisReport, kind: ExportKind) -> URL? {
        switch exportLatestRunResult(configuration: configuration, metrics: metrics, kind: kind) {
        case .success(let url):
            return url
        case .failure(let error):
            DataLayerLogger.error("ExportService exportLatestRun failed: \(error.description)")
            return nil
        }
    }

    func exportLatestRunResult(configuration: SimulationConfig, metrics: AnalysisReport, kind: ExportKind) -> Result<URL, DataLayerError> {
        let insight = insightsProvider.generateSummary(metrics: metrics, configuration: configuration)
        switch kind {
        case .json:
            let payload = LatestRunExportPayload(configuration: configuration, metrics: metrics, insight: insight, exportedAt: Date())
            do {
                let data = try encoder.encode(payload)
                return write(data: data, fileName: "cascading-latest-run.json")
            } catch {
                return .failure(.encodeFailed(type: "LatestRunExportPayload", underlying: error))
            }
        case .csv:
            let csv = makeCSV(configuration: configuration, metrics: metrics, insight: insight)
            guard let data = csv.data(using: .utf8) else {
                return .failure(.stringEncodingFailed(context: "LatestRunExportCSV"))
            }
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

    private func write(data: Data, fileName: String) -> Result<URL, DataLayerError> {
        let directory = fileManager.temporaryDirectory.appendingPathComponent("cascading-exports", isDirectory: true)
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            return .failure(.directoryCreateFailed(name: "cascading-exports", underlying: error))
        }

        let url = directory.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: .atomic)
            return .success(url)
        } catch {
            return .failure(.fileWriteFailed(file: fileName, underlying: error))
        }
    }

    private func makeCSV(configuration: SimulationConfig, metrics: AnalysisReport, insight: InsightSummary) -> String {
        let rows: [(String, String)] = [
            ("project_configuration", configuration.summaryLine),
            ("samples", "\(metrics.totalSamples)"),
            ("avg_depth", metrics.formattedMeanDepth),
            ("resonance_rate", metrics.formattedResonanceRate),
            ("deep_cascade_rate", metrics.formattedDeepCascadeRate),
            ("peak_depth", "\(metrics.peakPropagationDepth)"),
            ("peak_amplitude", NumericFormatter.currency(metrics.peakSingleRunAmplitude)),
            ("energy_ratio", metrics.formattedReturnRatio),
            ("cascade_share", NumericFormatter.percentage(metrics.cascadeAmplitudeShare)),
            ("insight_title", insight.title),
            ("insight_highlights", insight.highlights.joined(separator: " | "))
        ]
        return (["key,value"] + rows.map { "\($0.0),\($0.1.escapedCSVField)" }).joined(separator: "\n")
    }
}

private struct LatestRunExportPayload: Codable {
    let configuration: SimulationConfig
    let metrics: AnalysisReport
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
