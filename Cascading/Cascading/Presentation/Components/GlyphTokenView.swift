
import UIKit

final class GlyphTokenView: UIView {

    private let symbolView = UIImageView()
    private(set) var token: GlyphToken = .alphaNode

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureView() {
        layer.cornerRadius = DimensionAnchors.subtleRadius
        layer.borderWidth = 1
        clipsToBounds = true

        symbolView.contentMode = .scaleAspectFit
        symbolView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(symbolView)
        NSLayoutConstraint.activate([
            symbolView.centerXAnchor.constraint(equalTo: centerXAnchor),
            symbolView.centerYAnchor.constraint(equalTo: centerYAnchor),
            symbolView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.52),
            symbolView.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.52)
        ])
    }

    func populate(with token: GlyphToken, highlighted: Bool = false, dropping: Bool = false) {
        self.token = token
        let config = UIImage.SymbolConfiguration(weight: .semibold)
        symbolView.image = UIImage(systemName: token.symbolName, withConfiguration: config)
        symbolView.tintColor = token.chromaticHue
        backgroundColor = token.chromaticHue.withAlphaComponent(highlighted ? 0.55 : 0.15)
        layer.borderColor = token.chromaticHue.withAlphaComponent(highlighted ? 1.0 : 0.3).cgColor

        if highlighted {
            layer.shadowColor = token.chromaticHue.cgColor
            layer.shadowOpacity = 0.20
            layer.shadowRadius = 4
            layer.shadowOffset = CGSize(width: 0, height: 1)
            layer.masksToBounds = false
        } else {
            layer.shadowOpacity = 0
        }

        if dropping {
            transform = CGAffineTransform(translationX: 0, y: -30)
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn, animations: {
                self.transform = .identity
            })
        }
    }

    func animateElimination(completion: @escaping () -> Void) {
        UIView.animate(withDuration: 0.2, animations: {
            self.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
            self.alpha = 0
        }, completion: { _ in
            self.transform = .identity
            self.alpha = 1
            completion()
        })
    }

    func animateSpawn() {
        alpha = 0
        transform = CGAffineTransform(translationX: 0, y: -25).scaledBy(x: 0.5, y: 0.5)
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
            self.alpha = 1
            self.transform = .identity
        })
    }
}
