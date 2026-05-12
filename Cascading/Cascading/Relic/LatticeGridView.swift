//
//  LatticeGridView.swift
//  Cascading
//
//  Visual grid that renders the cascade lattice with animation.
//

import UIKit

final class LatticeGridView: UIView {

    private let columnSpan: Int
    private let rowDepth: Int
    private var tokenViews: [[GlyphTokenView]] = []

    private let stackView: UIStackView = {
        let sv = UIStackView.ornateColumn(spacing: DimensionAnchors.microSpacing)
        sv.distribution = .fillEqually
        return sv
    }()

    init(columnSpan: Int, rowDepth: Int) {
        self.columnSpan = columnSpan
        self.rowDepth = rowDepth
        super.init(frame: .zero)
        configureGrid()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureGrid() {
        backgroundColor = ChromaSpectrum.voidSurface
        layer.cornerRadius = DimensionAnchors.standardRadius
        layer.borderWidth = 0.5
        layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        layer.shadowColor = ChromaSpectrum.primaryText.cgColor
        layer.shadowOpacity = 0.06
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.masksToBounds = false

        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        let pad = DimensionAnchors.petiteSpacing
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: pad),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: pad),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -pad),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -pad)
        ])

        for _ in 0..<rowDepth {
            let rowStack = UIStackView.ornateRow(spacing: DimensionAnchors.microSpacing)
            rowStack.distribution = .fillEqually
            var rowViews: [GlyphTokenView] = []
            for _ in 0..<columnSpan {
                let tokenView = GlyphTokenView()
                tokenView.translatesAutoresizingMaskIntoConstraints = false
                rowStack.addArrangedSubview(tokenView)
                rowViews.append(tokenView)
            }
            tokenViews.append(rowViews)
            stackView.addArrangedSubview(rowStack)
        }
    }

    func refresh(with lattice: [[GlyphToken]], winningPositions: [(Int, Int)] = []) {
        let winningSet = Set(winningPositions.map { "\($0.0),\($0.1)" })
        for row in 0..<min(rowDepth, lattice.count) {
            for col in 0..<min(columnSpan, lattice[row].count) {
                let isWinning = winningSet.contains("\(row),\(col)")
                tokenViews[row][col].populate(with: lattice[row][col], highlighted: isWinning)
            }
        }
    }

    func animateElimination(at positions: [(Int, Int)], completion: @escaping () -> Void) {
        let group = DispatchGroup()
        for (row, col) in positions {
            guard row < tokenViews.count, col < tokenViews[row].count else { continue }
            group.enter()
            tokenViews[row][col].animateElimination { group.leave() }
        }
        group.notify(queue: .main, execute: completion)
    }

    func animateRefill() {
        for row in 0..<rowDepth {
            for col in 0..<columnSpan {
                tokenViews[row][col].animateSpawn()
            }
        }
    }

    func replicateState(from source: LatticeGridView) {
        for row in 0..<min(rowDepth, source.tokenViews.count) {
            for col in 0..<min(columnSpan, source.tokenViews[row].count) {
                let sourceView = source.tokenViews[row][col]
                tokenViews[row][col].populate(with: sourceView.token, highlighted: false)
            }
        }
    }
}
