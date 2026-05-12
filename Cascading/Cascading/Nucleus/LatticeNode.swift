//
//  LatticeNode.swift
//  Cascading
//
//  Represents a single cell within the slot lattice grid.
//

import Foundation

struct LatticeNode: Equatable {
    let row: Int
    let column: Int
    var glyph: GlyphToken
    var isHighlighted: Bool = false
    var isDropping: Bool = false

    var coordinateKey: String {
        "\(row)_\(column)"
    }

    static func == (lhs: LatticeNode, rhs: LatticeNode) -> Bool {
        lhs.row == rhs.row && lhs.column == rhs.column && lhs.glyph == rhs.glyph
    }
}
