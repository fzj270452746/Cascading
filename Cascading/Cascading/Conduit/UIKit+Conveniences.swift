//
//  UIKit+Conveniences.swift
//  Cascading
//
//  UIKit extensions for ergonomic layout and styling.
//

import UIKit

extension UIView {

    func adornWithGradientBorder(colors: [CGColor], lineWidth: CGFloat = 1.5, cornerRadius: CGFloat = 12) {
        layer.cornerRadius = cornerRadius
        let gradient = CAGradientLayer()
        gradient.colors = colors
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = bounds
        gradient.cornerRadius = cornerRadius

        let shape = CAShapeLayer()
        shape.lineWidth = lineWidth
        shape.path = UIBezierPath(roundedRect: bounds.insetBy(dx: lineWidth / 2, dy: lineWidth / 2), cornerRadius: cornerRadius).cgPath
        shape.strokeColor = UIColor.black.cgColor
        shape.fillColor = UIColor.clear.cgColor
        gradient.mask = shape
        layer.addSublayer(gradient)
    }

    // Replaces neon glow with a soft, natural drop shadow.
    func applyNeonGlow(color: UIColor = ChromaSpectrum.electricCyan, radius: CGFloat = 8, opacity: Float = 0.6) {
        layer.shadowColor = ChromaSpectrum.primaryText.cgColor
        layer.shadowRadius = min(radius * 0.5, 6)
        layer.shadowOpacity = min(opacity * 0.25, 0.12)
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.masksToBounds = false
    }

    func applyGlassmorphicSurface() {
        backgroundColor = ChromaSpectrum.deepCardBackground
        layer.cornerRadius = DimensionAnchors.standardRadius
        layer.borderWidth = 0.5
        layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        layer.shadowColor = ChromaSpectrum.primaryText.cgColor
        layer.shadowOpacity = 0.07
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 3)
        layer.masksToBounds = false
    }
}

extension UIButton {

    static func ornatePill(title: String, gradientColors: [CGColor] = ChromaSpectrum.primaryGradientPair) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = TypographyDeck.bodyLarge
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = DimensionAnchors.pillRadius
        button.clipsToBounds = true
        insertGradientBackground(for: button, colors: gradientColors)
        button.heightAnchor.constraint(equalToConstant: DimensionAnchors.primaryButtonHeight).isActive = true
        return button
    }

    static func ornateCompact(title: String, gradientColors: [CGColor] = ChromaSpectrum.accentGradientPair) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = TypographyDeck.body
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = DimensionAnchors.subtleRadius
        button.clipsToBounds = true
        insertGradientBackground(for: button, colors: gradientColors)
        button.heightAnchor.constraint(equalToConstant: DimensionAnchors.compactButtonHeight).isActive = true
        return button
    }

    private static func insertGradientBackground(for button: UIButton, colors: [CGColor]) {
        let gradientBg = GradientBackgroundView(colors: colors)
        gradientBg.applyCornerRadius(button.layer.cornerRadius)
        gradientBg.translatesAutoresizingMaskIntoConstraints = false
        button.insertSubview(gradientBg, at: 0)
        NSLayoutConstraint.activate([
            gradientBg.topAnchor.constraint(equalTo: button.topAnchor),
            gradientBg.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            gradientBg.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            gradientBg.bottomAnchor.constraint(equalTo: button.bottomAnchor)
        ])
    }
}

extension UILabel {

    static func chromaLabel(text: String, font: UIFont = TypographyDeck.body,
                             color: UIColor = ChromaSpectrum.primaryText,
                             alignment: NSTextAlignment = .left) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = font
        label.textColor = color
        label.textAlignment = alignment
        return label
    }

    static func statLabel(value: String, subtitle: String) -> UILabel {
        let label = UILabel()
        let attributed = NSMutableAttributedString(
            string: value + "\n",
            attributes: [
                .font: TypographyDeck.statDisplay,
                .foregroundColor: ChromaSpectrum.electricCyan
            ]
        )
        attributed.append(NSAttributedString(
            string: subtitle,
            attributes: [
                .font: TypographyDeck.caption,
                .foregroundColor: ChromaSpectrum.subduedText
            ]
        ))
        label.attributedText = attributed
        label.numberOfLines = 2
        label.textAlignment = .center
        return label
    }
}

extension UIStackView {

    static func ornateColumn(spacing: CGFloat = DimensionAnchors.baseSpacing) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = spacing
        stack.alignment = .fill
        stack.distribution = .fill
        return stack
    }

    static func ornateRow(spacing: CGFloat = DimensionAnchors.baseSpacing) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = spacing
        stack.alignment = .center
        stack.distribution = .fill
        return stack
    }
}

extension CAGradientLayer {

    static func chromaticFlow(within bounds: CGRect, colors: [CGColor] = ChromaSpectrum.primaryGradientPair) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.colors = colors
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = bounds
        return gradient
    }
}

// UIView subclass whose backing layer is a CAGradientLayer.
// Because the layer IS the view's layer, Auto Layout keeps the frame in sync automatically —
// no need to update it in viewDidLayoutSubviews.
final class GradientBackgroundView: UIView {

    override class var layerClass: AnyClass { CAGradientLayer.self }

    private var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }

    init(colors: [CGColor],
         startPoint: CGPoint = CGPoint(x: 0, y: 0),
         endPoint: CGPoint = CGPoint(x: 1, y: 1)) {
        super.init(frame: .zero)
        gradientLayer.colors = colors
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func applyCornerRadius(_ radius: CGFloat) {
        gradientLayer.cornerRadius = radius
    }
}
