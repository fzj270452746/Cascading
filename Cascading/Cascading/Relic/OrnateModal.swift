//
//  OrnateModal.swift
//  Cascading
//
//  Custom-styled modal dialog replacing system alerts.
//

import UIKit

final class OrnateModal: UIView {

    private let backdropView = UIView()
    private let dialogContainer = UIView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let actionStack = UIStackView()
    private var dismissAction: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static func present(
        in parent: UIView,
        title: String,
        message: String,
        confirmTitle: String = "Confirm",
        cancelTitle: String? = nil,
        onConfirm: (() -> Void)? = nil,
        onCancel: (() -> Void)? = nil
    ) {
        let modal = OrnateModal(frame: parent.bounds)
        modal.configureBackdrop()
        modal.configureDialog()
        modal.configureContent(title: title, message: message)
        modal.configureActions(confirmTitle: confirmTitle, cancelTitle: cancelTitle, onConfirm: onConfirm, onCancel: onCancel)
        modal.dismissAction = { modal.animateDismiss() }
        modal.animatePresentation()
        parent.addSubview(modal)
    }

    private func configureBackdrop() {
        backdropView.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        backdropView.frame = bounds
        backdropView.alpha = 0
        addSubview(backdropView)

        let tap = UITapGestureRecognizer(target: self, action: #selector(backdropTapped))
        backdropView.addGestureRecognizer(tap)
    }

    private func configureDialog() {
        dialogContainer.backgroundColor = ChromaSpectrum.deepCardBackground
        dialogContainer.layer.cornerRadius = DimensionAnchors.pronouncedRadius
        dialogContainer.layer.borderWidth = 0.5
        dialogContainer.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        dialogContainer.layer.shadowColor = ChromaSpectrum.primaryText.cgColor
        dialogContainer.layer.shadowOpacity = 0.12
        dialogContainer.layer.shadowRadius = 16
        dialogContainer.layer.shadowOffset = CGSize(width: 0, height: 6)
        dialogContainer.layer.masksToBounds = false
        dialogContainer.translatesAutoresizingMaskIntoConstraints = false
        dialogContainer.alpha = 0
        dialogContainer.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        addSubview(dialogContainer)

        let maxWidth = DimensionAnchors.maximumContentSpan - DimensionAnchors.generousSpacing * 2
        NSLayoutConstraint.activate([
            dialogContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            dialogContainer.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -20),
            dialogContainer.widthAnchor.constraint(lessThanOrEqualToConstant: maxWidth),
            dialogContainer.widthAnchor.constraint(greaterThanOrEqualToConstant: 260)
        ])
    }

    private func configureContent(title: String, message: String) {
        titleLabel.text = title
        titleLabel.font = TypographyDeck.secondaryTitle
        titleLabel.textColor = ChromaSpectrum.primaryText
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        messageLabel.text = message
        messageLabel.font = TypographyDeck.body
        messageLabel.textColor = ChromaSpectrum.subduedText
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        let contentStack = UIStackView.ornateColumn(spacing: DimensionAnchors.petiteSpacing)
        contentStack.alignment = .center
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(messageLabel)

        dialogContainer.addSubview(contentStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: dialogContainer.topAnchor, constant: DimensionAnchors.ampleSpacing),
            contentStack.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor, constant: DimensionAnchors.ampleSpacing),
            contentStack.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor, constant: -DimensionAnchors.ampleSpacing)
        ])
    }

    private func configureActions(confirmTitle: String, cancelTitle: String?, onConfirm: (() -> Void)?, onCancel: (() -> Void)?) {
        actionStack.axis = .horizontal
        actionStack.spacing = DimensionAnchors.baseSpacing
        actionStack.distribution = .fillEqually
        actionStack.translatesAutoresizingMaskIntoConstraints = false
        dialogContainer.addSubview(actionStack)

        if let cancelTitle = cancelTitle {
            let cancelButton = UIButton.ornateCompact(title: cancelTitle, gradientColors: [
                ChromaSpectrum.subduedText.cgColor,
                ChromaSpectrum.subduedText.withAlphaComponent(0.6).cgColor
            ])
            cancelButton.addAction(UIAction { [weak self] _ in
                onCancel?()
                self?.dismissAction?()
            }, for: .touchUpInside)
            actionStack.addArrangedSubview(cancelButton)
        }

        let confirmButton = UIButton.ornatePill(title: confirmTitle)
        confirmButton.addAction(UIAction { [weak self] _ in
            onConfirm?()
            self?.dismissAction?()
        }, for: .touchUpInside)
        actionStack.addArrangedSubview(confirmButton)

        NSLayoutConstraint.activate([
            actionStack.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: DimensionAnchors.ampleSpacing),
            actionStack.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor, constant: DimensionAnchors.ampleSpacing),
            actionStack.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor, constant: -DimensionAnchors.ampleSpacing),
            actionStack.bottomAnchor.constraint(equalTo: dialogContainer.bottomAnchor, constant: -DimensionAnchors.ampleSpacing)
        ])
    }

    private func animatePresentation() {
        UIView.animate(withDuration: 0.25) {
            self.backdropView.alpha = 1
        }
        UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
            self.dialogContainer.alpha = 1
            self.dialogContainer.transform = .identity
        })
    }

    private func animateDismiss() {
        UIView.animate(withDuration: 0.2, animations: {
            self.dialogContainer.alpha = 0
            self.dialogContainer.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
            self.backdropView.alpha = 0
        }, completion: { _ in
            self.removeFromSuperview()
        })
    }

    @objc private func backdropTapped() {
        dismissAction?()
    }
}
