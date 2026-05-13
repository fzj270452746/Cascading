//
//  AureoleIndicator.swift
//  Cascading
//
//  Circular progress/stat indicator with glowing ring and center label.
//

import UIKit

final class AureoleIndicator: UIView {

    private let backgroundArc = CAShapeLayer()
    private let foregroundArc = CAShapeLayer()
    private let centerLabel = UILabel()

    private var arcFraction: CGFloat = 0
    private var arcColor: UIColor = ChromaSpectrum.electricCyan

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayers()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureLayers() {
        backgroundArc.fillColor = UIColor.clear.cgColor
        backgroundArc.strokeColor = ChromaSpectrum.hairlineBorder.cgColor
        backgroundArc.lineWidth = 6
        backgroundArc.lineCap = .round
        layer.addSublayer(backgroundArc)

        foregroundArc.fillColor = UIColor.clear.cgColor
        foregroundArc.strokeColor = arcColor.cgColor
        foregroundArc.lineWidth = 6
        foregroundArc.lineCap = .round
        foregroundArc.strokeEnd = 0
        layer.addSublayer(foregroundArc)

        centerLabel.textAlignment = .center
        centerLabel.numberOfLines = 3
        centerLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(centerLabel)
        NSLayoutConstraint.activate([
            centerLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            centerLabel.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, multiplier: 0.7)
        ])
    }

    func setProgress(_ fraction: CGFloat, color: UIColor, animated: Bool = true) {
        arcFraction = max(0, min(1, fraction))
        arcColor = color
        foregroundArc.strokeColor = color.cgColor

        if animated {
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = 0
            animation.toValue = arcFraction
            animation.duration = 0.8
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            foregroundArc.add(animation, forKey: "arcProgress")
        }
        foregroundArc.strokeEnd = arcFraction

        layer.shadowColor = color.cgColor
        layer.shadowOpacity = 0.15
        layer.shadowRadius = 6
        layer.shadowOffset = .zero
        layer.masksToBounds = false
    }

    func setCentralText(value: String, subtitle: String) {
        let attributed = NSMutableAttributedString(
            string: value + "\n",
            attributes: [
                .font: TypographyDeck.statSmall,
                .foregroundColor: ChromaSpectrum.primaryText
            ]
        )
        attributed.append(NSAttributedString(
            string: subtitle,
            attributes: [
                .font: TypographyDeck.caption,
                .foregroundColor: ChromaSpectrum.subduedText
            ]
        ))
        centerLabel.attributedText = attributed
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - 8
        let arcPath = UIBezierPath(arcCenter: center, radius: radius, startAngle: -.pi / 2, endAngle: .pi * 1.5, clockwise: true)
        backgroundArc.path = arcPath.cgPath
        foregroundArc.path = arcPath.cgPath
    }
}
