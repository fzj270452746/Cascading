import Foundation

final class FieldInitializer {

    private let columnSpan: Int
    private let rowDepth: Int
    private let particleWeights: [ParticleVariant: Double]
    private var weightedVariants: [(variant: ParticleVariant, cumulativeWeight: Double)] = []
    private let totalWeight: Double

    init(columnSpan: Int, rowDepth: Int, particleWeights: [ParticleVariant: Double]) {
        self.columnSpan = columnSpan
        self.rowDepth = rowDepth
        self.particleWeights = particleWeights.isEmpty
            ? ParticleVariant.allCases.reduce(into: [:]) { $0[$1] = 1.0 }
            : particleWeights
        totalWeight = self.particleWeights.values.reduce(0, +)

        var cumulative: Double = 0
        weightedVariants = ParticleVariant.allCases.compactMap { variant in
            guard let weight = self.particleWeights[variant], weight > 0 else { return nil }
            cumulative += weight
            return (variant, cumulative)
        }
    }

    func generateField() -> [[ParticleVariant]] {
        (0..<rowDepth).map { _ in
            (0..<columnSpan).map { _ in randomVariant() }
        }
    }

    func generateRow() -> [ParticleVariant] {
        (0..<columnSpan).map { _ in randomVariant() }
    }

    func generateParticles(count: Int) -> [ParticleVariant] {
        (0..<count).map { _ in randomVariant() }
    }

    private func randomVariant() -> ParticleVariant {
        let point = Double.random(in: 0...totalWeight)
        for (variant, cumulative) in weightedVariants {
            if point <= cumulative { return variant }
        }
        return weightedVariants.last?.variant ?? .alphaNode
    }
}

// Backward-compatible alias
typealias LatticeGenerator = FieldInitializer
extension FieldInitializer {
    convenience init(columnSpan: Int, rowDepth: Int, glyphWeights: [ParticleVariant: Double]) {
        self.init(columnSpan: columnSpan, rowDepth: rowDepth, particleWeights: glyphWeights)
    }
    func spawnLattice() -> [[ParticleVariant]] { generateField() }
    func spawnReplacementRow() -> [ParticleVariant] { generateRow() }
    func spawnSymbols(count: Int) -> [ParticleVariant] { generateParticles(count: count) }
}
