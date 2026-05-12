import Foundation

final class AmplitudeTracker {

    let amplitudeMode: AmplitudeMode
    private var currentDepth: Int = 0
    private(set) var log: [Int] = []

    init(mode: AmplitudeMode) {
        self.amplitudeMode = mode
    }

    var currentLevel: Int {
        amplitudeMode.multiplier(at: currentDepth)
    }

    func advance() {
        log.append(currentLevel)
        currentDepth += 1
    }

    func reset() {
        currentDepth = 0
        log = []
    }

    func snapshot() -> [Int] { log }
}

// Backward-compatible alias
typealias AmplifierProgression = AmplitudeTracker
extension AmplitudeTracker {
    convenience init(kind: AmplitudeMode) { self.init(mode: kind) }
    var amplificationKind: AmplitudeMode { amplitudeMode }
    var progressionLog: [Int] {
        get { log }
        set { log = newValue }
    }
    var progressionSequence: [Int] { log }
    func advanceChain() { advance() }
    var currentMultiplier: Int { currentLevel }
}
