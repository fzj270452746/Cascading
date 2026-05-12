import Foundation

struct SimulationConfig: Codable {
    var columnSpan: Int = 5
    var rowDepth: Int = 6
    var sampleCount: Int = 10_000
    var seedEnergy: Double = 1.0
    var propagationRule: PropagationRule = .lineBased
    var refillStrategy: RefillStrategy = .gravityDrop
    var amplitudeMode: AmplitudeMode = .progressive
    var particleDistribution: [ParticleVariant: Double] = [:]
    var maxPropagationDepth: Int = 20

    init() {
        particleDistribution = [
            .alphaNode:   0.30,
            .betaNode:    0.22,
            .gammaNode:   0.18,
            .deltaNode:   0.12,
            .epsilonNode: 0.08,
            .zetaNode:    0.05,
            .etaNode:     0.03,
            .thetaNode:   0.02
        ]
    }

    func validate() -> Bool {
        columnSpan >= 3 && columnSpan <= 8 &&
        rowDepth >= 3 && rowDepth <= 10 &&
        sampleCount >= 100 && sampleCount <= 1_000_000 &&
        seedEnergy > 0 &&
        maxPropagationDepth >= 1 && maxPropagationDepth <= 100
    }

    var summaryLine: String {
        "\(columnSpan)×\(rowDepth) · \(propagationRule.label) · \(amplitudeMode.label) · \(NumericFormatter.compactCount(sampleCount)) samples"
    }
}

// Backward-compatible alias
typealias ParameterManifest = SimulationConfig
extension SimulationConfig {
    var iterationCount: Int {
        get { sampleCount }
        set { sampleCount = newValue }
    }
    var baseWager: Double {
        get { seedEnergy }
        set { seedEnergy = newValue }
    }
    var eliminationRule: PropagationRule {
        get { propagationRule }
        set { propagationRule = newValue }
    }
    var replenishMode: RefillStrategy {
        get { refillStrategy }
        set { refillStrategy = newValue }
    }
    var amplificationKind: AmplitudeMode {
        get { amplitudeMode }
        set { amplitudeMode = newValue }
    }
    var glyphOccurrenceWeights: [ParticleVariant: Double] {
        get { particleDistribution }
        set { particleDistribution = newValue }
    }
    var maximumTorrentDepth: Int {
        get { maxPropagationDepth }
        set { maxPropagationDepth = newValue }
    }
}

enum PropagationRule: String, Codable, CaseIterable {
    case lineBased    = "Linear Scan"
    case clusterMatch = "Cluster Match"
    case waysToWin    = "Adjacency Path"

    var label: String { rawValue }
    var descriptor: String { rawValue }
}

enum RefillStrategy: String, Codable, CaseIterable {
    case gravityDrop    = "Gravity Drop"
    case stochasticFill = "Stochastic Fill"

    var label: String { rawValue }
    var descriptor: String { rawValue }
}

// Backward-compatible alias
typealias EliminationRule = PropagationRule
typealias ReplenishMode   = RefillStrategy

enum AmplitudeMode: String, Codable, CaseIterable {
    case constant    = "Fixed Rate"
    case progressive = "Progressive"
    case geometric   = "Geometric"

    var label: String { rawValue }
    var descriptor: String { rawValue }

    func multiplier(at depth: Int) -> Int {
        switch self {
        case .constant:    return 1
        case .progressive: return depth + 1
        case .geometric:   return max(1, Int(pow(2.0, Double(depth))))
        }
    }
}

// Backward-compatible alias
typealias AmplificationKind = AmplitudeMode
