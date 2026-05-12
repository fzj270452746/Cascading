//
//  SpectrumComparisonSanctuary.swift
//  Cascading
//
//  Side-by-side comparison of multiple simulation configurations.
//  Inspired by A/B testing workflows.
//

import UIKit

final class SpectrumComparisonSanctuary: UIViewController {

    private let scrollContainer = UIScrollView()
    private let contentStack = UIStackView()

    private let pageHeader = UILabel()
    private let subtitleHint = UILabel()

    // Configuration A card
    private let configACard = ComparisonCardView()
    private let configBCard = ComparisonCardView()

    private let compareButton = UIButton(type: .custom)
    private let diffStack = UIStackView()
    private let comparisonInsightLabel = UILabel()

    private var configA: ParameterManifest?
    private var configB: ParameterManifest?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaSpectrum.abyssBackground
        configureScrollContainer()
        configureHeader()
        configureConfigCards()
        configureCompareButton()
        configureDiffSection()
    }

    private func configureScrollContainer() {
        scrollContainer.showsVerticalScrollIndicator = false
        scrollContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollContainer)

        NSLayoutConstraint.activate([
            scrollContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        contentStack.axis = .vertical
        contentStack.spacing = DimensionAnchors.baseSpacing
        contentStack.alignment = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollContainer.addSubview(contentStack)

        let inset = DimensionAnchors.contentHorizontalInset + DimensionAnchors.baseSpacing
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollContainer.topAnchor, constant: DimensionAnchors.ampleSpacing),
            contentStack.leadingAnchor.constraint(equalTo: scrollContainer.leadingAnchor, constant: inset),
            contentStack.trailingAnchor.constraint(equalTo: scrollContainer.trailingAnchor, constant: -inset),
            contentStack.bottomAnchor.constraint(equalTo: scrollContainer.bottomAnchor, constant: -DimensionAnchors.ampleSpacing),
            contentStack.widthAnchor.constraint(equalTo: scrollContainer.frameLayoutGuide.widthAnchor, constant: -(inset * 2))
        ])
    }

    private func configureHeader() {
        pageHeader.text = "Spectrum Compare"
        pageHeader.font = TypographyDeck.primaryTitle
        pageHeader.textColor = ChromaSpectrum.primaryText

        subtitleHint.font = TypographyDeck.body
        subtitleHint.textColor = ChromaSpectrum.subduedText
        subtitleHint.numberOfLines = 0
        subtitleHint.text = "Compare two configurations side-by-side. Configure each variant below, then run the comparison."

        let headerStack = UIStackView.ornateColumn(spacing: 4)
        headerStack.addArrangedSubview(pageHeader)
        headerStack.addArrangedSubview(subtitleHint)
        contentStack.addArrangedSubview(headerStack)
    }

    private func configureConfigCards() {
        let cardsRow = UIStackView.ornateRow(spacing: DimensionAnchors.petiteSpacing)
        cardsRow.distribution = .fillEqually

        configACard.populate(label: "Config A", color: ChromaSpectrum.electricCyan)
        configBCard.populate(label: "Config B", color: ChromaSpectrum.neonMagenta)

        configACard.onConfigureTapped = { [weak self] in self?.configureVariant(isA: true) }
        configBCard.onConfigureTapped = { [weak self] in self?.configureVariant(isA: false) }

        cardsRow.addArrangedSubview(configACard)
        cardsRow.addArrangedSubview(configBCard)
        contentStack.addArrangedSubview(cardsRow)
    }

    private func configureCompareButton() {
        compareButton.setTitle("Compare Configurations", for: .normal)
        compareButton.titleLabel?.font = TypographyDeck.bodyLarge
        compareButton.setTitleColor(ChromaSpectrum.primaryText, for: .normal)
        compareButton.layer.cornerRadius = DimensionAnchors.pillRadius
        compareButton.clipsToBounds = true
        compareButton.translatesAutoresizingMaskIntoConstraints = false
        compareButton.heightAnchor.constraint(equalToConstant: DimensionAnchors.primaryButtonHeight).isActive = true

        let gradient = CAGradientLayer.chromaticFlow(
            within: CGRect(x: 0, y: 0, width: 300, height: DimensionAnchors.primaryButtonHeight),
            colors: ChromaSpectrum.accentGradientPair
        )
        gradient.name = "compareGradient"
        compareButton.layer.insertSublayer(gradient, at: 0)

        compareButton.addTarget(self, action: #selector(runComparison), for: .touchUpInside)
        contentStack.addArrangedSubview(compareButton)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        compareButton.layer.sublayers?.first(where: { $0.name == "compareGradient" })?.frame = compareButton.bounds
    }

    private func configureDiffSection() {
        diffStack.axis = .vertical
        diffStack.spacing = DimensionAnchors.petiteSpacing
        diffStack.alpha = 0
        comparisonInsightLabel.font = TypographyDeck.body
        comparisonInsightLabel.textColor = ChromaSpectrum.subduedText
        comparisonInsightLabel.numberOfLines = 0
        contentStack.addArrangedSubview(diffStack)
    }

    @objc private func runComparison() {
        guard let configA = configA, let configB = configB else {
            OrnateModal.present(
                in: view,
                title: "Configuration Required",
                message: "Please configure both variants before comparing.",
                confirmTitle: "OK"
            )
            return
        }

        compareButton.setTitle("Analyzing...", for: .normal)
        compareButton.alpha = 0.6

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            let kernelA = AvalancheKernel(parameterManifest: configA)
            let kernelB = AvalancheKernel(parameterManifest: configB)

            let outcomesA = kernelA.executeBatch()
            let outcomesB = kernelB.executeBatch()

            let metricsA = kernelA.computeMetrics(from: outcomesA)
            let metricsB = kernelB.computeMetrics(from: outcomesB)

            DispatchQueue.main.async {
                self.compareButton.setTitle("Compare Configurations", for: .normal)
                self.compareButton.alpha = 1.0
                self.showComparisonResult(metricsA: metricsA, metricsB: metricsB)
            }
        }
    }

    private func configureVariant(isA: Bool) {
        OrnateModal.present(
            in: view,
            title: isA ? "Configure Variant A" : "Configure Variant B",
            message: "Use the Config tab to adjust parameters, then return here to set them as the comparison variant.",
            confirmTitle: "Use Config",
            cancelTitle: "Cancel",
            onConfirm: { [weak self] in
                let config = SimulationCache.shared.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
                if isA {
                    self?.configA = config
                    self?.configACard.populateSummary(config: config)
                } else {
                    self?.configB = config
                    self?.configBCard.populateSummary(config: config)
                }
            }
        )
    }

    private func showComparisonResult(metricsA: MetricsManifest, metricsB: MetricsManifest) {
        diffStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        diffStack.alpha = 1

        let title = UILabel.chromaLabel(
            text: "Comparison Results",
            font: TypographyDeck.tertiaryTitle,
            color: ChromaSpectrum.primaryText
        )
        diffStack.addArrangedSubview(title)

        diffStack.addArrangedSubview(buildDiffRow(
            metric: "Avg Chain",
            valueA: metricsA.formattedMeanTorrentLength,
            valueB: metricsB.formattedMeanTorrentLength
        ))
        diffStack.addArrangedSubview(buildDiffRow(
            metric: "Burst Rate (≥3)",
            valueA: metricsA.formattedBurstFrequency,
            valueB: metricsB.formattedBurstFrequency
        ))
        diffStack.addArrangedSubview(buildDiffRow(
            metric: "Large Cascade (≥5)",
            valueA: metricsA.formattedLargeCascadeRate,
            valueB: metricsB.formattedLargeCascadeRate
        ))
        diffStack.addArrangedSubview(buildDiffRow(
            metric: "Max Chain",
            valueA: "\(metricsA.peakTorrentLength)",
            valueB: "\(metricsB.peakTorrentLength)"
        ))
        diffStack.addArrangedSubview(buildDiffRow(
            metric: "RTP",
            valueA: metricsA.formattedReturnRatio,
            valueB: metricsB.formattedReturnRatio
        ))
        diffStack.addArrangedSubview(buildDiffRow(
            metric: "Detonation Index",
            valueA: NumericFormatter.decimal(metricsA.detonationIndex),
            valueB: NumericFormatter.decimal(metricsB.detonationIndex)
        ))

        comparisonInsightLabel.text = InsightEngine.shared.generateComparisonSummary(left: metricsA, right: metricsB).combinedText
        diffStack.addArrangedSubview(comparisonInsightLabel)
    }

    private func buildDiffRow(metric: String, valueA: String, valueB: String) -> UIView {
        let container = UIView()
        container.backgroundColor = ChromaSpectrum.deepCardBackground
        container.layer.cornerRadius = DimensionAnchors.subtleRadius
        container.layer.borderWidth = 0.5
        container.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        container.translatesAutoresizingMaskIntoConstraints = false

        let metricLabel = UILabel.chromaLabel(text: metric, font: TypographyDeck.bodySmall, color: ChromaSpectrum.subduedText, alignment: .left)
        let aLabel = UILabel.chromaLabel(text: valueA, font: TypographyDeck.statSmall, color: ChromaSpectrum.electricCyan, alignment: .center)
        let bLabel = UILabel.chromaLabel(text: valueB, font: TypographyDeck.statSmall, color: ChromaSpectrum.neonMagenta, alignment: .center)

        let row = UIStackView.ornateRow(spacing: DimensionAnchors.tinySpacing)
        row.distribution = .fill
        row.translatesAutoresizingMaskIntoConstraints = false

        row.addArrangedSubview(metricLabel)
        row.addArrangedSubview(aLabel)
        row.addArrangedSubview(bLabel)

        metricLabel.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.4).isActive = true
        aLabel.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.3).isActive = true
        bLabel.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.3).isActive = true

        container.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: container.topAnchor, constant: DimensionAnchors.tinySpacing),
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: DimensionAnchors.petiteSpacing),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -DimensionAnchors.petiteSpacing),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -DimensionAnchors.tinySpacing)
        ])

        return container
    }
}

// MARK: - Comparison Card View
private final class ComparisonCardView: UIView {

    private let labelBanner = UILabel()
    private let configSummary = UILabel()
    private let configureTrigger = UIButton(type: .custom)

    var onConfigureTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureView() {
        backgroundColor = ChromaSpectrum.deepCardBackground
        layer.cornerRadius = DimensionAnchors.standardRadius
        layer.borderWidth = 0.5
        layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor

        labelBanner.font = TypographyDeck.tertiaryTitle
        labelBanner.textAlignment = .center
        labelBanner.textColor = ChromaSpectrum.primaryText

        configSummary.font = TypographyDeck.caption
        configSummary.textColor = ChromaSpectrum.subduedText
        configSummary.numberOfLines = 0
        configSummary.textAlignment = .center
        configSummary.text = "Tap to configure"

        configureTrigger.setTitle("Configure", for: .normal)
        configureTrigger.titleLabel?.font = TypographyDeck.captionLarge
        configureTrigger.setTitleColor(ChromaSpectrum.electricCyan, for: .normal)
        configureTrigger.layer.borderWidth = 1
        configureTrigger.layer.borderColor = ChromaSpectrum.electricCyan.withAlphaComponent(0.4).cgColor
        configureTrigger.layer.cornerRadius = DimensionAnchors.subtleRadius
        configureTrigger.addTarget(self, action: #selector(didTapConfigure), for: .touchUpInside)

        let stack = UIStackView.ornateColumn(spacing: DimensionAnchors.tinySpacing)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(labelBanner)
        stack.addArrangedSubview(configSummary)
        stack.addArrangedSubview(configureTrigger)

        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: DimensionAnchors.baseSpacing),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DimensionAnchors.petiteSpacing),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DimensionAnchors.petiteSpacing),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -DimensionAnchors.baseSpacing),
            configureTrigger.heightAnchor.constraint(equalToConstant: DimensionAnchors.compactButtonHeight),
            configureTrigger.widthAnchor.constraint(equalToConstant: 120)
        ])
    }

    func populate(label: String, color: UIColor) {
        labelBanner.text = label
        labelBanner.textColor = color
        layer.borderColor = color.withAlphaComponent(0.2).cgColor
    }

    func populateSummary(config: ParameterManifest) {
        configSummary.text = "\(config.columnSpan)x\(config.rowDepth) · \(config.eliminationRule.descriptor)\n\(config.amplificationKind.descriptor) · \(NumericFormatter.compactCount(config.iterationCount)) spins"
    }

    @objc private func didTapConfigure() {
        onConfigureTapped?()
    }
}
