//
//  MetricsDashboardSanctuary.swift
//  Cascading
//
//  Statistics dashboard showing chain distribution, ring indicators,
//  multiplier curves, and cascade contribution analysis.
//

import UIKit

final class MetricsDashboardSanctuary: UIViewController {

    private let scrollContainer = UIScrollView()
    private let contentStack = UIStackView()

    private let pageHeader = UILabel()
    private let statusIndicator = UILabel()

    // Ring indicators
    private let avgChainRing = AureoleIndicator()
    private let burstRateRing = AureoleIndicator()
    private let detIndexRing = AureoleIndicator()

    // Bar chart
    private let distributionChart = AstralBarGraph()

    // Multiplier curve
    private let multiplierCurveChart = AmplifierCurveGraph()

    // Tier breakdown
    private let tierPanel = UIView()
    private let fleetingTierLabel = UILabel()
    private let moderateTierLabel = UILabel()
    private let prolongedTierLabel = UILabel()

    // Contribution pie (simplified as colored bars)
    private let contributionPanel = UIView()
    private let barContainer = UIView()
    private let cascadeBar = UIView()
    private let normalBar = UIView()
    private let insightLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaSpectrum.abyssBackground
        configureScrollContainer()
        configureHeader()
        configureRingIndicators()
        configureDistributionChart()
        configureMultiplierCurve()
        configureTierBreakdown()
        configureContributionPanel()
        configureInsightPanel()
        loadLatestMetrics()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadLatestMetrics()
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
        pageHeader.text = "Torrent Metrics"
        pageHeader.font = TypographyDeck.primaryTitle
        pageHeader.textColor = ChromaSpectrum.primaryText

        statusIndicator.font = TypographyDeck.body
        statusIndicator.textColor = ChromaSpectrum.subduedText
        statusIndicator.text = "Run a simulation to view analytics"

        let headerStack = UIStackView.ornateColumn(spacing: 4)
        headerStack.addArrangedSubview(pageHeader)
        headerStack.addArrangedSubview(statusIndicator)
        contentStack.addArrangedSubview(headerStack)
    }

    private func configureRingIndicators() {
        let ringsContainer = UIStackView.ornateRow(spacing: DimensionAnchors.petiteSpacing)
        ringsContainer.distribution = .fillEqually

        [avgChainRing, burstRateRing, detIndexRing].forEach { ring in
            ring.translatesAutoresizingMaskIntoConstraints = false
            ring.heightAnchor.constraint(equalTo: ring.widthAnchor).isActive = true
            ringsContainer.addArrangedSubview(ring)
        }

        avgChainRing.setCentralText(value: "--", subtitle: "Avg Chain")
        burstRateRing.setCentralText(value: "--", subtitle: "Burst Rate")
        detIndexRing.setCentralText(value: "--", subtitle: "Detonation\nIndex")

        avgChainRing.setProgress(0, color: ChromaSpectrum.electricCyan, animated: false)
        burstRateRing.setProgress(0, color: ChromaSpectrum.auroraGreen, animated: false)
        detIndexRing.setProgress(0, color: ChromaSpectrum.solarFlare, animated: false)

        contentStack.addArrangedSubview(ringsContainer)
    }

    private func configureDistributionChart() {
        let sectionTitle = UILabel.chromaLabel(
            text: "Chain Length Distribution",
            font: TypographyDeck.tertiaryTitle,
            color: ChromaSpectrum.primaryText
        )

        distributionChart.translatesAutoresizingMaskIntoConstraints = false
        distributionChart.heightAnchor.constraint(equalToConstant: 180).isActive = true

        let card = buildCardContainer(containing: [sectionTitle, distributionChart])
        contentStack.addArrangedSubview(card)
    }

    private func configureMultiplierCurve() {
        let sectionTitle = UILabel.chromaLabel(
            text: "Amplifier Progression",
            font: TypographyDeck.tertiaryTitle,
            color: ChromaSpectrum.primaryText
        )

        multiplierCurveChart.translatesAutoresizingMaskIntoConstraints = false
        multiplierCurveChart.heightAnchor.constraint(equalToConstant: 160).isActive = true

        let card = buildCardContainer(containing: [sectionTitle, multiplierCurveChart])
        contentStack.addArrangedSubview(card)
    }

    private func configureTierBreakdown() {
        let sectionTitle = UILabel.chromaLabel(
            text: "Chain Tier Partition",
            font: TypographyDeck.tertiaryTitle,
            color: ChromaSpectrum.primaryText
        )

        let tierRow = UIStackView.ornateRow(spacing: DimensionAnchors.petiteSpacing)
        tierRow.distribution = .fillEqually

        fleetingTierLabel.font = TypographyDeck.statSmall
        fleetingTierLabel.textColor = ChromaSpectrum.plasmaViolet
        fleetingTierLabel.textAlignment = .center
        fleetingTierLabel.numberOfLines = 2
        fleetingTierLabel.text = "--%\nFleeting (1-2)"

        moderateTierLabel.font = TypographyDeck.statSmall
        moderateTierLabel.textColor = ChromaSpectrum.electricCyan
        moderateTierLabel.textAlignment = .center
        moderateTierLabel.numberOfLines = 2
        moderateTierLabel.text = "--%\nModerate (3-5)"

        prolongedTierLabel.font = TypographyDeck.statSmall
        prolongedTierLabel.textColor = ChromaSpectrum.solarFlare
        prolongedTierLabel.textAlignment = .center
        prolongedTierLabel.numberOfLines = 2
        prolongedTierLabel.text = "--%\nProlonged (6+)"

        tierRow.addArrangedSubview(fleetingTierLabel)
        tierRow.addArrangedSubview(moderateTierLabel)
        tierRow.addArrangedSubview(prolongedTierLabel)

        let card = buildCardContainer(containing: [sectionTitle, tierRow])
        contentStack.addArrangedSubview(card)
    }

    private func configureContributionPanel() {
        let sectionTitle = UILabel.chromaLabel(
            text: "Cascade Prize Contribution",
            font: TypographyDeck.tertiaryTitle,
            color: ChromaSpectrum.primaryText
        )

        barContainer.backgroundColor = ChromaSpectrum.voidSurface
        barContainer.layer.cornerRadius = DimensionAnchors.subtleRadius
        barContainer.translatesAutoresizingMaskIntoConstraints = false
        barContainer.heightAnchor.constraint(equalToConstant: 36).isActive = true

        cascadeBar.backgroundColor = ChromaSpectrum.neonMagenta
        cascadeBar.layer.cornerRadius = 4
        cascadeBar.translatesAutoresizingMaskIntoConstraints = false

        normalBar.backgroundColor = ChromaSpectrum.electricCyan
        normalBar.layer.cornerRadius = 4
        normalBar.translatesAutoresizingMaskIntoConstraints = false

        barContainer.addSubview(normalBar)
        barContainer.addSubview(cascadeBar)

        let cascadeLabel = UILabel.chromaLabel(text: "Cascade", font: TypographyDeck.caption, color: ChromaSpectrum.neonMagenta)
        let normalLabel = UILabel.chromaLabel(text: "Normal", font: TypographyDeck.caption, color: ChromaSpectrum.electricCyan)

        let legendRow = UIStackView.ornateRow(spacing: DimensionAnchors.baseSpacing)
        legendRow.addArrangedSubview(cascadeLabel)
        legendRow.addArrangedSubview(normalLabel)
        legendRow.addArrangedSubview(UIView()) // spacer

        let card = buildCardContainer(containing: [sectionTitle, barContainer, legendRow])
        contentStack.addArrangedSubview(card)
    }

    private func configureInsightPanel() {
        let sectionTitle = UILabel.chromaLabel(
            text: "Insight Summary",
            font: TypographyDeck.tertiaryTitle,
            color: ChromaSpectrum.primaryText
        )

        insightLabel.font = TypographyDeck.body
        insightLabel.textColor = ChromaSpectrum.subduedText
        insightLabel.numberOfLines = 0
        insightLabel.text = "Run a simulation to generate a summary."

        let card = buildCardContainer(containing: [sectionTitle, insightLabel])
        contentStack.addArrangedSubview(card)
    }

    private func buildCardContainer(containing subviews: [UIView]) -> UIView {
        let card = UIView()
        card.backgroundColor = ChromaSpectrum.deepCardBackground
        card.layer.cornerRadius = DimensionAnchors.standardRadius
        card.layer.borderWidth = 0.5
        card.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        card.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView.ornateColumn(spacing: DimensionAnchors.petiteSpacing)
        stack.translatesAutoresizingMaskIntoConstraints = false
        subviews.forEach { stack.addArrangedSubview($0) }

        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: DimensionAnchors.baseSpacing),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: DimensionAnchors.baseSpacing),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -DimensionAnchors.baseSpacing),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -DimensionAnchors.baseSpacing)
        ])

        return card
    }

    // MARK: - Data Loading
    private func loadLatestMetrics() {
        guard let metrics = SimulationCache.shared.retrieveMetrics(forKey: "latest") else {
            statusIndicator.text = "No simulation data yet — run a torrent first"
            return
        }
        renderMetrics(metrics)
    }

    func renderMetrics(_ metrics: MetricsManifest) {
        statusIndicator.text = "\(NumericFormatter.compactCount(metrics.totalIterations)) iterations · RTP: \(metrics.formattedReturnRatio)"

        avgChainRing.setCentralText(value: metrics.formattedMeanTorrentLength, subtitle: "Avg Chain")
        burstRateRing.setCentralText(value: metrics.formattedBurstFrequency, subtitle: "Burst Rate")
        detIndexRing.setCentralText(value: NumericFormatter.decimal(metrics.detonationIndex), subtitle: "Detonation\nIndex")

        avgChainRing.setProgress(CGFloat(min(metrics.meanTorrentLength / 10, 1)), color: ChromaSpectrum.electricCyan)
        burstRateRing.setProgress(CGFloat(metrics.burstFrequency), color: ChromaSpectrum.auroraGreen)
        detIndexRing.setProgress(CGFloat(min(metrics.detonationIndex / 20, 1)), color: ChromaSpectrum.solarFlare)

        // Distribution chart data
        let sortedKeys = metrics.chainLengthDistribution.keys.sorted()
        let barData: [(label: String, value: Double)] = sortedKeys.prefix(10).map { key in
            (label: "\(key)", value: metrics.chainLengthDistribution[key] ?? 0)
        }
        distributionChart.populate(with: barData)

        // Multiplier curve
        multiplierCurveChart.populate(amplificationPoints: metrics.representativeAmplificationSequence)

        // Tier breakdown
        let tiers = metrics.tieredDistribution
        fleetingTierLabel.text = "\(NumericFormatter.percentage(tiers.fleeting))\nFleeting (1-2)"
        moderateTierLabel.text = "\(NumericFormatter.percentage(tiers.moderate))\nModerate (3-5)"
        prolongedTierLabel.text = "\(NumericFormatter.percentage(tiers.prolonged))\nProlonged (6+)"

        // Contribution ratio
        let cascadeRatio = metrics.cascadePrizeContribution
        let normalRatio = 1.0 - cascadeRatio

        cascadeBar.frame = CGRect(x: 0, y: 0, width: 0, height: 36)
        normalBar.frame = CGRect(x: 0, y: 0, width: 0, height: 36)

        DispatchQueue.main.async {
            let totalWidth = self.barContainer.bounds.width
            UIView.animate(withDuration: 0.5) {
                self.cascadeBar.frame = CGRect(x: 0, y: 0, width: totalWidth * CGFloat(cascadeRatio), height: 36)
                self.normalBar.frame = CGRect(x: totalWidth * CGFloat(cascadeRatio), y: 0, width: totalWidth * CGFloat(normalRatio), height: 36)
            }
        }

        let configuration = SimulationCache.shared.retrieveConfiguration(forKey: "current") ?? ParameterManifest()
        insightLabel.text = InsightEngine.shared.generateSummary(metrics: metrics, configuration: configuration).combinedText

        SimulationCache.shared.storeMetrics(metrics, forKey: "latest")
    }
}
