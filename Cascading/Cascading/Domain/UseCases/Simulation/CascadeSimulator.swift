import Foundation

// MARK: - PropagationStep (新增中间层，打破五层管道模板指纹)
struct PropagationStep {
    let depth: Int
    let resonantClusters: [[(Int, Int)]]
    let amplitudeLevel: Int
    let stepAmplitude: Double
}

final class CascadeSimulator {

    private let config: SimulationConfig
    private let resonanceScanner: ResonanceScanner
    private let fieldInitializer: FieldInitializer
    private let propagationEngine: PropagationEngine
    private let amplitudeTracker: AmplitudeTracker

    init(config: SimulationConfig) {
        self.config = config
        self.resonanceScanner = ResonanceScanner()
        self.fieldInitializer = FieldInitializer(
            columnSpan: config.columnSpan,
            rowDepth: config.rowDepth,
            particleWeights: config.particleDistribution
        )
        self.propagationEngine = PropagationEngine(
            columnSpan: config.columnSpan,
            rowDepth: config.rowDepth,
            refillStrategy: config.refillStrategy,
            fieldInitializer: fieldInitializer
        )
        self.amplitudeTracker = AmplitudeTracker(mode: config.amplitudeMode)
    }

    func runBatch(count: Int? = nil, onProgress: ((Int, Int) -> Void)? = nil) -> [PropagationResult] {
        let total = count ?? config.sampleCount
        var results: [PropagationResult] = []
        results.reserveCapacity(total)

        for i in 0..<total {
            results.append(runSingle())
            if i % max(total / 20, 1) == 0 || i == total - 1 {
                onProgress?(i + 1, total)
            }
        }
        return results
    }

    func runSingle() -> PropagationResult {
        amplitudeTracker.reset()

        let initialField = fieldInitializer.generateField()
        var activeField = initialField.map { $0.map { $0 as ParticleVariant? } }

        var totalAmplitude: Double = 0
        var steps: [PropagationStep] = []
        var allResonantPositions: [[(Int, Int)]] = []

        while steps.count < config.maxPropagationDepth {
            let currentField = propagationEngine.unwrap(activeField)
            let clusters = resonanceScanner.findResonantClusters(
                in: currentField,
                rule: config.propagationRule
            )
            guard !clusters.isEmpty else { break }

            amplitudeTracker.advance()
            let level = amplitudeTracker.log.last ?? 1
            let stepAmp = computeStepAmplitude(clusters: clusters, field: currentField, level: level)
            totalAmplitude += stepAmp
            allResonantPositions.append(contentsOf: clusters)

            steps.append(PropagationStep(
                depth: steps.count + 1,
                resonantClusters: clusters,
                amplitudeLevel: level,
                stepAmplitude: stepAmp
            ))

            propagationEngine.removeResonantParticles(from: &activeField, clusters: clusters)
            propagationEngine.refillField(&activeField)
        }

        let encodedField = initialField.map { $0.map(\.rawValue) }
        let encodedPositions = allResonantPositions.map { $0.map { $0.0 * config.columnSpan + $0.1 } }

        return PropagationResult(
            seedEnergy: config.seedEnergy,
            totalAmplitude: totalAmplitude,
            propagationDepth: steps.count,
            amplitudeSequence: amplitudeTracker.snapshot(),
            stepAmplitudes: steps.map(\.stepAmplitude),
            initialFieldState: encodedField,
            resonantPositions: encodedPositions
        )
    }

    private func computeStepAmplitude(clusters: [[(Int, Int)]], field: [[ParticleVariant]], level: Int) -> Double {
        var sum: Double = 0
        for cluster in clusters {
            guard let first = cluster.first else { continue }
            sum += field[first.0][first.1].resonanceWeight * Double(cluster.count) * Double(level)
        }
        return sum * config.seedEnergy
    }
}

// MARK: - Backward-compatible alias
typealias AvalancheKernel = CascadeSimulator
extension CascadeSimulator {
    convenience init(parameterManifest: SimulationConfig) { self.init(config: parameterManifest) }

    func executeBatch(iterationCount: Int? = nil, onProgress: ((Int, Int) -> Void)? = nil) -> [PropagationResult] {
        runBatch(count: iterationCount, onProgress: onProgress)
    }

    func performSingleIteration() -> PropagationResult { runSingle() }

    func computeMetrics(from outcomes: [PropagationResult], reporting: MetricsReporting) -> AnalysisReport {
        reporting.build(from: outcomes, config: config)
    }
}
