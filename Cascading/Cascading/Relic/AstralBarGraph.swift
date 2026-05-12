//
//  AstralBarGraph.swift
//  Cascading
//
//  Custom bar chart for displaying chain-length distribution.
//

import UIKit

final class AstralBarGraph: UIView {

    private var barData: [(label: String, value: Double)] = []
    private var barLayers: [CAShapeLayer] = []
    private var labelViews: [UILabel] = []
    private let barColors: [UIColor] = [
        ChromaSpectrum.plasmaViolet,
        ChromaSpectrum.electricCyan,
        ChromaSpectrum.auroraGreen,
        ChromaSpectrum.solarFlare,
        ChromaSpectrum.neonMagenta,
        ChromaSpectrum.emberOrange
    ]

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func populate(with data: [(label: String, value: Double)]) {
        barData = data
        barLayers.forEach { $0.removeFromSuperlayer() }
        labelViews.forEach { $0.removeFromSuperview() }
        barLayers.removeAll()
        labelViews.removeAll()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        drawBarChart()
    }

    private func drawBarChart() {
        guard !barData.isEmpty, bounds.height > 0 else { return }

        // Clear previous layers and labels before redrawing
        barLayers.forEach { $0.removeFromSuperlayer() }
        labelViews.forEach { $0.removeFromSuperview() }
        barLayers.removeAll()
        labelViews.removeAll()

        let maxValue = barData.map(\.value).max() ?? 1.0
        let chartWidth = bounds.width - 24
        let chartHeight = bounds.height - 40
        let barSpacing: CGFloat = 6
        let barWidth = max(12, (chartWidth - CGFloat(barData.count - 1) * barSpacing) / CGFloat(barData.count))

        CATransaction.begin()
        CATransaction.setAnimationDuration(0.6)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeInEaseOut))

        for (index, datum) in barData.enumerated() {
            let barHeight = maxValue > 0 ? CGFloat(datum.value / maxValue) * chartHeight : 0
            let xPos = CGFloat(index) * (barWidth + barSpacing) + 12
            let yPos = chartHeight - barHeight + 4

            let barLayer = CAShapeLayer()
            let barPath = UIBezierPath(roundedRect: CGRect(x: xPos, y: yPos, width: barWidth, height: barHeight),
                                        cornerRadius: DimensionAnchors.subtleRadius)
            barLayer.path = barPath.cgPath
            barLayer.fillColor = barColors[index % barColors.count].cgColor
            barLayer.shadowColor = ChromaSpectrum.primaryText.cgColor
            barLayer.shadowOpacity = 0.08
            barLayer.shadowRadius = 3
            barLayer.shadowOffset = CGSize(width: 0, height: 1)
            layer.addSublayer(barLayer)
            barLayers.append(barLayer)

            let label = UILabel.chromaLabel(
                text: datum.label,
                font: TypographyDeck.caption,
                color: ChromaSpectrum.subduedText,
                alignment: .center
            )
            label.frame = CGRect(x: xPos - 4, y: chartHeight + 8, width: barWidth + 8, height: 20)
            addSubview(label)
            labelViews.append(label)

            if datum.value > 0 {
                let valueLabel = UILabel.chromaLabel(
                    text: NumericFormatter.percentage(datum.value, fractionalDigits: 0),
                    font: TypographyDeck.caption,
                    color: barColors[index % barColors.count],
                    alignment: .center
                )
                valueLabel.frame = CGRect(x: xPos - 4, y: yPos - 18, width: barWidth + 8, height: 14)
                addSubview(valueLabel)
                labelViews.append(valueLabel)
            }
        }
        CATransaction.commit()
    }
}
