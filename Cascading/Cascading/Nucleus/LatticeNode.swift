import Foundation

struct FieldNode: Equatable {
    let row: Int
    let column: Int
    var particle: ParticleVariant
    var isResonant: Bool = false
    var isDropping: Bool = false

    var coordinateKey: String { "\(row)_\(column)" }

    static func == (lhs: FieldNode, rhs: FieldNode) -> Bool {
        lhs.row == rhs.row && lhs.column == rhs.column && lhs.particle == rhs.particle
    }
}

// Backward-compatible alias
typealias LatticeNode = FieldNode
extension FieldNode {
    var glyph: ParticleVariant {
        get { particle }
        set { particle = newValue }
    }
    var isHighlighted: Bool {
        get { isResonant }
        set { isResonant = newValue }
    }
}
