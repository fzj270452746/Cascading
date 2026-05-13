import UIKit

enum ComponentStyle {
    static func applyCardSurface(to view: UIView, emphasized: Bool = false) {
        view.backgroundColor = ChromaSpectrum.deepCardBackground
        view.layer.cornerRadius = emphasized ? DimensionAnchors.pronouncedRadius : DimensionAnchors.standardRadius
        view.layer.borderWidth = 0.5
        view.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        view.layer.shadowColor = ChromaSpectrum.primaryText.cgColor
        view.layer.shadowOpacity = emphasized ? 0.09 : 0.07
        view.layer.shadowRadius = emphasized ? 10 : 8
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
        view.layer.masksToBounds = false
    }

    static func applyPrimaryButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = TypographyDeck.bodyLarge
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = DimensionAnchors.pillRadius
        button.clipsToBounds = true
        insertGradientBackground(for: button, colors: ChromaSpectrum.primaryGradientPair)
        button.heightAnchor.constraint(equalToConstant: DimensionAnchors.primaryButtonHeight).isActive = true
    }

    static func applySecondaryButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = TypographyDeck.body
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = DimensionAnchors.subtleRadius
        button.clipsToBounds = true
        insertGradientBackground(for: button, colors: ChromaSpectrum.accentGradientPair)
        button.heightAnchor.constraint(equalToConstant: DimensionAnchors.compactButtonHeight).isActive = true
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

