//
//  TorrentTimelineStrip.swift
//  Cascading
//
//  Horizontal timeline strip showing cascade chain progression.
//

import UIKit

final class TorrentTimelineStrip: UIView {

    private let scrollView = UIScrollView()
    private let stripStack = UIStackView()
    private var chainNodes: [UIView] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureStrip()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureStrip() {
        backgroundColor = ChromaSpectrum.voidSurface
        layer.cornerRadius = DimensionAnchors.standardRadius
        heightAnchor.constraint(equalToConstant: 80).isActive = true

        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])

        stripStack.axis = .horizontal
        stripStack.spacing = 8
        stripStack.alignment = .center
        stripStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stripStack)

        NSLayoutConstraint.activate([
            stripStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stripStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stripStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stripStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stripStack.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
    }

    func populate(chainPrizes: [Double], multipliers: [Int]) {
        chainNodes.forEach { $0.removeFromSuperview() }
        chainNodes.removeAll()

        guard !chainPrizes.isEmpty else {
            let emptyLabel = UILabel.chromaLabel(
                text: "No cascade chains in this spin",
                font: TypographyDeck.caption,
                color: ChromaSpectrum.subduedText,
                alignment: .center
            )
            stripStack.addArrangedSubview(emptyLabel)
            chainNodes.append(emptyLabel)
            return
        }

        for (index, prize) in chainPrizes.enumerated() {
            let node = createChainNode(chainIndex: index + 1, prize: prize,
                                       multiplier: index < multipliers.count ? multipliers[index] : 1)
            stripStack.addArrangedSubview(node)
            chainNodes.append(node)
        }

        layoutIfNeeded()
        if scrollView.contentSize.width > scrollView.bounds.width {
            let bottomOffset = CGPoint(x: scrollView.contentSize.width - scrollView.bounds.width, y: 0)
            scrollView.setContentOffset(bottomOffset, animated: true)
        }
    }

    private func createChainNode(chainIndex: Int, prize: Double, multiplier: Int) -> UIView {
        let container = UIView()
        container.backgroundColor = ChromaSpectrum.electricCyan.withAlphaComponent(0.08)
        container.layer.cornerRadius = 8
        container.layer.borderWidth = 1
        container.layer.borderColor = ChromaSpectrum.electricCyan.withAlphaComponent(0.3).cgColor

        let stack = UIStackView.ornateColumn(spacing: 2)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        let titleLabel = UILabel.chromaLabel(
            text: "Chain \(chainIndex)",
            font: TypographyDeck.caption,
            color: ChromaSpectrum.electricCyan,
            alignment: .center
        )
        stack.addArrangedSubview(titleLabel)

        let valueLabel = UILabel.chromaLabel(
            text: "x\(multiplier) · \(NumericFormatter.currency(prize))",
            font: TypographyDeck.caption,
            color: ChromaSpectrum.primaryText,
            alignment: .center
        )
        stack.addArrangedSubview(valueLabel)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            container.widthAnchor.constraint(equalToConstant: 100),
            container.heightAnchor.constraint(equalToConstant: 56)
        ])

        return container
    }
}
