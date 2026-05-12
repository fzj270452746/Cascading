//
//  AmplifierProgression.swift
//  Cascading
//
//  Manages multiplier progression across cascade chains.
//

import Foundation

final class AmplifierProgression {

    let amplificationKind: AmplificationKind
    private var currentDepth: Int = 0
    public var progressionLog: [Int] = []

    init(kind: AmplificationKind) {
        self.amplificationKind = kind
    }

    var currentMultiplier: Int {
        amplificationKind.multiplier(at: currentDepth)
    }

    var progressionSequence: [Int] {
        progressionLog
    }

    func advanceChain() {
        progressionLog.append(currentMultiplier)
        currentDepth += 1
    }

    func reset() {
        currentDepth = 0
        progressionLog = []
    }

    func snapshot() -> [Int] {
        progressionLog
    }
}
