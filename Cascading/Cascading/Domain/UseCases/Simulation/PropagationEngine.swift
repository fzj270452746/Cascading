import Foundation

final class PropagationEngine {

    private let columnSpan: Int
    private let rowDepth: Int
    private let refillStrategy: RefillStrategy
    private let fieldInitializer: FieldInitializer

    init(columnSpan: Int, rowDepth: Int, refillStrategy: RefillStrategy, fieldInitializer: FieldInitializer) {
        self.columnSpan = columnSpan
        self.rowDepth = rowDepth
        self.refillStrategy = refillStrategy
        self.fieldInitializer = fieldInitializer
    }

    func removeResonantParticles(from field: inout [[ParticleVariant?]], clusters: [[(Int, Int)]]) {
        for cluster in clusters {
            for (row, col) in cluster { field[row][col] = nil }
        }
    }

    func applyGravityDrop(to field: inout [[ParticleVariant?]]) {
        for col in 0..<columnSpan {
            var stack: [ParticleVariant] = []
            for row in 0..<rowDepth {
                if let p = field[row][col] { stack.append(p) }
            }
            let empty = rowDepth - stack.count
            let fill = fieldInitializer.generateParticles(count: empty)
            for row in 0..<rowDepth {
                field[row][col] = row < empty ? fill[row] : stack[row - empty]
            }
        }
    }

    func applyStochasticFill(to field: inout [[ParticleVariant?]]) {
        for col in 0..<columnSpan {
            for row in 0..<rowDepth {
                if field[row][col] == nil {
                    field[row][col] = fieldInitializer.generateRow()[col]
                }
            }
        }
    }

    func refillField(_ field: inout [[ParticleVariant?]]) {
        switch refillStrategy {
        case .gravityDrop:    applyGravityDrop(to: &field)
        case .stochasticFill: applyStochasticFill(to: &field)
        }
    }

    func unwrap(_ optionalField: [[ParticleVariant?]]) -> [[ParticleVariant]] {
        optionalField.map { row in row.map { $0 ?? .alphaNode } }
    }
}

// Backward-compatible alias
typealias TorrentProcessor = PropagationEngine
extension PropagationEngine {
    convenience init(columnSpan: Int, rowDepth: Int, replenishMode: RefillStrategy, latticeGenerator: FieldInitializer) {
        self.init(columnSpan: columnSpan, rowDepth: rowDepth, refillStrategy: replenishMode, fieldInitializer: latticeGenerator)
    }
    func exciseWinningSymbols(from lattice: inout [[ParticleVariant?]], winningClusters: [[(Int, Int)]]) {
        removeResonantParticles(from: &lattice, clusters: winningClusters)
    }
    func replenishLattice(_ lattice: inout [[ParticleVariant?]]) { refillField(&lattice) }
    func unwrapLattice(_ optionalLattice: [[ParticleVariant?]]) -> [[ParticleVariant]] { unwrap(optionalLattice) }
}
