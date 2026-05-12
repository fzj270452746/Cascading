import Foundation

struct PropagationResult: Codable {
    let seedEnergy: Double
    let totalAmplitude: Double
    let propagationDepth: Int
    let amplitudeSequence: [Int]
    let stepAmplitudes: [Double]
    let initialFieldState: [[Int]]
    let resonantPositions: [[Int]]

    var meanStepAmplitude: Double {
        guard !amplitudeSequence.isEmpty else { return 1.0 }
        return Double(amplitudeSequence.reduce(0, +)) / Double(amplitudeSequence.count)
    }

    var peakAmplitude: Int {
        amplitudeSequence.max() ?? 1
    }
}

// Backward-compatible alias
typealias TorrentOutcome = PropagationResult
extension PropagationResult {
    var baseWager: Double { seedEnergy }
    var cumulativePrize: Double { totalAmplitude }
    var torrentChainCount: Int { propagationDepth }
    var amplificationSequence: [Int] { amplitudeSequence }
    var chainPrizes: [Double] { stepAmplitudes }
    var initialLatticeState: [[Int]] { initialFieldState }
    var winningPositions: [[Int]] { resonantPositions }
    var meanChainMultiplier: Double { meanStepAmplitude }
    var peakChainMultiplier: Int { peakAmplitude }

    init(baseWager: Double, cumulativePrize: Double, torrentChainCount: Int,
         amplificationSequence: [Int], chainPrizes: [Double],
         initialLatticeState: [[Int]], winningPositions: [[Int]]) {
        self.seedEnergy = baseWager
        self.totalAmplitude = cumulativePrize
        self.propagationDepth = torrentChainCount
        self.amplitudeSequence = amplificationSequence
        self.stepAmplitudes = chainPrizes
        self.initialFieldState = initialLatticeState
        self.resonantPositions = winningPositions
    }
}
