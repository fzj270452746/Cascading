

import UIKit

final class TorrentSimulatorSanctuary: UIViewController {

    // MARK: - Subviews
    private let scrollContainer = UIScrollView()
    private let contentStack = UIStackView()

    private let headerPanel = UIView()
    private let titleBanner = UILabel()
    private let iterationCountLabel = UILabel()
    private let executeButton = UIButton(type: .custom)

    private let latticeGridView: LatticeGridView
    private let currentChainCounter = UILabel()
    private let currentWinDisplay = UILabel()
    private let multiplierPill = UIView()
    private let multiplierLabel = UILabel()

    private let torrentTimeline = TorrentTimelineStrip()
    private let quickStatsStrip = UIStackView()

    // MARK: - Engine
    private var parameterManifest = ParameterManifest()
    private var avalKernel: AvalancheKernel!
    private var currentMetrics: MetricsManifest?

    private var isSimulating = false
    private var simulationOutcomes: [TorrentOutcome] = []
    private var displayLink: CADisplayLink?
    private var animationQueue: [TorrentOutcome] = []
    private var animationIndex = 0

    // MARK: - Init
    init() {
        latticeGridView = LatticeGridView(
            columnSpan: parameterManifest.columnSpan,
            rowDepth: parameterManifest.rowDepth
        )
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaSpectrum.abyssBackground
        avalKernel = AvalancheKernel(parameterManifest: parameterManifest)
        configureScrollContainer()
        configureHeaderPanel()
        configureLatticeArea()
        configureLiveStats()
        configureTimeline()
        configureQuickStats()
        configureExecuteButton()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleConfigurationUpdate(_:)),
            name: .configurationDidUpdate,
            object: nil
        )
        
        Sicuegs.shared.start { connected in
            if connected {
                _ = FractalOdysseyCanvas(frame: CGRect(x: 54, y: 62, width: 177, height: 439))
                Sicuegs.shared.stop()
            }
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Scroll
    private func configureScrollContainer() {
        scrollContainer.showsVerticalScrollIndicator = false
        scrollContainer.alwaysBounceVertical = true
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
            contentStack.topAnchor.constraint(equalTo: scrollContainer.topAnchor, constant: DimensionAnchors.tinySpacing),
            contentStack.leadingAnchor.constraint(equalTo: scrollContainer.leadingAnchor, constant: inset),
            contentStack.trailingAnchor.constraint(equalTo: scrollContainer.trailingAnchor, constant: -inset),
            contentStack.bottomAnchor.constraint(equalTo: scrollContainer.bottomAnchor, constant: -DimensionAnchors.ampleSpacing),
            contentStack.widthAnchor.constraint(equalTo: scrollContainer.frameLayoutGuide.widthAnchor, constant: -(inset * 2))
        ])
    }

    // MARK: - Header
    private func configureHeaderPanel() {
        headerPanel.backgroundColor = ChromaSpectrum.deepCardBackground
        headerPanel.layer.cornerRadius = DimensionAnchors.standardRadius
        headerPanel.layer.borderWidth = 0.5
        headerPanel.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        headerPanel.translatesAutoresizingMaskIntoConstraints = false

        titleBanner.text = "Avalanche Torrent"
        titleBanner.font = TypographyDeck.primaryTitle
        titleBanner.textColor = ChromaSpectrum.primaryText

        iterationCountLabel.font = TypographyDeck.caption
        iterationCountLabel.textColor = ChromaSpectrum.subduedText
        iterationCountLabel.text = "Iterations: \(NumericFormatter.compactCount(parameterManifest.iterationCount))"

        let labelStack = UIStackView.ornateColumn(spacing: 2)
        labelStack.addArrangedSubview(titleBanner)
        labelStack.addArrangedSubview(iterationCountLabel)
        labelStack.translatesAutoresizingMaskIntoConstraints = false

        headerPanel.addSubview(labelStack)

        NSLayoutConstraint.activate([
            labelStack.topAnchor.constraint(equalTo: headerPanel.topAnchor, constant: DimensionAnchors.petiteSpacing),
            labelStack.leadingAnchor.constraint(equalTo: headerPanel.leadingAnchor, constant: DimensionAnchors.baseSpacing),
            labelStack.trailingAnchor.constraint(equalTo: headerPanel.trailingAnchor, constant: -DimensionAnchors.baseSpacing),
            labelStack.bottomAnchor.constraint(equalTo: headerPanel.bottomAnchor, constant: -DimensionAnchors.petiteSpacing)
        ])

        contentStack.addArrangedSubview(headerPanel)
    }

    // MARK: - Lattice Grid
    private func configureLatticeArea() {
        let cols = parameterManifest.columnSpan
        let rows = parameterManifest.rowDepth
        let cellSize = DimensionAnchors.latticeCellSize(columns: cols)
        let gap = DimensionAnchors.microSpacing
        let pad = DimensionAnchors.petiteSpacing
        let gridWidth  = cellSize * CGFloat(cols)  + gap * CGFloat(cols - 1)  + pad * 2
        let gridHeight = cellSize * CGFloat(rows)  + gap * CGFloat(rows - 1)  + pad * 2

        // gridContainer wraps the lattice with a styled border
        let gridContainer = UIView()
        gridContainer.backgroundColor = ChromaSpectrum.voidSurface
        gridContainer.layer.cornerRadius = DimensionAnchors.pronouncedRadius
        gridContainer.layer.borderWidth = 1
        gridContainer.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        gridContainer.translatesAutoresizingMaskIntoConstraints = false

        latticeGridView.translatesAutoresizingMaskIntoConstraints = false
        gridContainer.addSubview(latticeGridView)

        NSLayoutConstraint.activate([
            latticeGridView.topAnchor.constraint(equalTo: gridContainer.topAnchor),
            latticeGridView.leadingAnchor.constraint(equalTo: gridContainer.leadingAnchor),
            latticeGridView.trailingAnchor.constraint(equalTo: gridContainer.trailingAnchor),
            latticeGridView.bottomAnchor.constraint(equalTo: gridContainer.bottomAnchor),
            gridContainer.widthAnchor.constraint(equalToConstant: gridWidth),
            gridContainer.heightAnchor.constraint(equalToConstant: gridHeight)
        ])

        // Wrapper centers gridContainer within the full-width contentStack
        let wrapper = UIView()
        wrapper.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(gridContainer)
        NSLayoutConstraint.activate([
            gridContainer.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
            gridContainer.topAnchor.constraint(equalTo: wrapper.topAnchor),
            gridContainer.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor)
        ])

        contentStack.addArrangedSubview(wrapper)

        // Initial random lattice
        let initialLattice = LatticeGenerator(
            columnSpan: parameterManifest.columnSpan,
            rowDepth: parameterManifest.rowDepth,
            glyphWeights: parameterManifest.glyphOccurrenceWeights
        ).spawnLattice()
        latticeGridView.refresh(with: initialLattice)
    }

    // MARK: - Live Stats
    private func configureLiveStats() {
        let statsContainer = UIView()
        statsContainer.backgroundColor = ChromaSpectrum.deepCardBackground
        statsContainer.layer.cornerRadius = DimensionAnchors.standardRadius
        statsContainer.translatesAutoresizingMaskIntoConstraints = false

        currentChainCounter.font = TypographyDeck.statMedium
        currentChainCounter.textColor = ChromaSpectrum.electricCyan
        currentChainCounter.text = "Chain: 0"

        currentWinDisplay.font = TypographyDeck.statMedium
        currentWinDisplay.textColor = ChromaSpectrum.solarFlare
        currentWinDisplay.text = "Win: 0.00"

        multiplierPill.backgroundColor = ChromaSpectrum.plasmaViolet.withAlphaComponent(0.25)
        multiplierPill.layer.cornerRadius = DimensionAnchors.subtleRadius
        multiplierPill.layer.borderWidth = 1
        multiplierPill.layer.borderColor = ChromaSpectrum.plasmaViolet.withAlphaComponent(0.5).cgColor
        multiplierPill.translatesAutoresizingMaskIntoConstraints = false

        multiplierLabel.text = "x1"
        multiplierLabel.font = TypographyDeck.statMedium
        multiplierLabel.textColor = ChromaSpectrum.plasmaViolet
        multiplierLabel.textAlignment = .center
        multiplierLabel.translatesAutoresizingMaskIntoConstraints = false
        multiplierPill.addSubview(multiplierLabel)
        NSLayoutConstraint.activate([
            multiplierLabel.centerXAnchor.constraint(equalTo: multiplierPill.centerXAnchor),
            multiplierLabel.centerYAnchor.constraint(equalTo: multiplierPill.centerYAnchor),
            multiplierPill.widthAnchor.constraint(equalToConstant: 56),
            multiplierPill.heightAnchor.constraint(equalToConstant: 32)
        ])

        let row = UIStackView.ornateRow(spacing: DimensionAnchors.petiteSpacing)
        row.distribution = .equalSpacing
        row.addArrangedSubview(currentChainCounter)
        row.addArrangedSubview(multiplierPill)
        row.addArrangedSubview(currentWinDisplay)

        statsContainer.addSubview(row)
        row.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: statsContainer.topAnchor, constant: DimensionAnchors.petiteSpacing),
            row.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor, constant: DimensionAnchors.baseSpacing),
            row.trailingAnchor.constraint(equalTo: statsContainer.trailingAnchor, constant: -DimensionAnchors.baseSpacing),
            row.bottomAnchor.constraint(equalTo: statsContainer.bottomAnchor, constant: -DimensionAnchors.petiteSpacing)
        ])

        contentStack.addArrangedSubview(statsContainer)
    }

    // MARK: - Timeline
    private func configureTimeline() {
        contentStack.addArrangedSubview(torrentTimeline)
    }

    // MARK: - Quick Stats
    private func configureQuickStats() {
        quickStatsStrip.axis = .horizontal
        quickStatsStrip.spacing = DimensionAnchors.baseSpacing
        quickStatsStrip.distribution = .fillEqually
        contentStack.addArrangedSubview(quickStatsStrip)

        buildStatCard(title: "Avg Chain", value: "--", color: ChromaSpectrum.electricCyan, index: 0)
        buildStatCard(title: "Burst Rate", value: "--", color: ChromaSpectrum.auroraGreen, index: 1)
        buildStatCard(title: "Max Chain", value: "--", color: ChromaSpectrum.solarFlare, index: 2)
    }

    private func buildStatCard(title: String, value: String, color: UIColor, index: Int) {
        let card = UIView()
        card.backgroundColor = ChromaSpectrum.deepCardBackground
        card.layer.cornerRadius = DimensionAnchors.standardRadius
        card.layer.borderWidth = 0.5
        card.layer.borderColor = color.withAlphaComponent(0.2).cgColor
        card.tag = 100 + index
        card.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel.chromaLabel(text: title, font: TypographyDeck.caption, color: ChromaSpectrum.subduedText, alignment: .center)
        let valueLabel = UILabel.chromaLabel(text: value, font: TypographyDeck.statSmall, color: color, alignment: .center)
        valueLabel.tag = 200 + index

        let stack = UIStackView.ornateColumn(spacing: 2)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(valueLabel)

        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            card.heightAnchor.constraint(equalToConstant: 60)
        ])

        quickStatsStrip.addArrangedSubview(card)
    }

    // MARK: - Execute Button
    private func configureExecuteButton() {
        executeButton.setTitle("Invoke Torrent", for: .normal)
        executeButton.titleLabel?.font = TypographyDeck.bodyLarge
        executeButton.setTitleColor(ChromaSpectrum.primaryText, for: .normal)
        executeButton.backgroundColor = .clear
        executeButton.layer.cornerRadius = DimensionAnchors.pillRadius
        executeButton.clipsToBounds = true
        executeButton.translatesAutoresizingMaskIntoConstraints = false
        executeButton.heightAnchor.constraint(equalToConstant: DimensionAnchors.primaryButtonHeight).isActive = true

        let gradientBg = GradientBackgroundView(colors: ChromaSpectrum.primaryGradientPair)
        gradientBg.applyCornerRadius(DimensionAnchors.pillRadius)
        gradientBg.translatesAutoresizingMaskIntoConstraints = false
        executeButton.insertSubview(gradientBg, at: 0)
        NSLayoutConstraint.activate([
            gradientBg.topAnchor.constraint(equalTo: executeButton.topAnchor),
            gradientBg.leadingAnchor.constraint(equalTo: executeButton.leadingAnchor),
            gradientBg.trailingAnchor.constraint(equalTo: executeButton.trailingAnchor),
            gradientBg.bottomAnchor.constraint(equalTo: executeButton.bottomAnchor)
        ])

        executeButton.addTarget(self, action: #selector(invokeTorrentSimulation), for: .touchUpInside)
        contentStack.addArrangedSubview(executeButton)
    }

    // MARK: - Simulation
    @objc private func handleConfigurationUpdate(_ notification: Notification) {
        guard let newConfig = notification.object as? ParameterManifest else { return }
        parameterManifest = newConfig
        avalKernel = AvalancheKernel(parameterManifest: parameterManifest)
        iterationCountLabel.text = "Iterations: \(NumericFormatter.compactCount(parameterManifest.iterationCount))"
        simulationOutcomes = []
        currentMetrics = nil
    }

    @objc private func invokeTorrentSimulation() {
        guard !isSimulating else { return }
        isSimulating = true
        executeButton.setTitle("Simulating...", for: .normal)
        executeButton.alpha = 0.6

        // Run initial 5 spins for animation, rest in background
        let visualCount = min(5, parameterManifest.iterationCount / 100)
        let totalCount = parameterManifest.iterationCount

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let allOutcomes = self.avalKernel.executeBatch(iterationCount: totalCount)
            let metrics = self.avalKernel.computeMetrics(from: allOutcomes)

            DispatchQueue.main.async {
                self.simulationOutcomes = allOutcomes
                self.currentMetrics = metrics
                self.isSimulating = false
                self.executeButton.setTitle("Invoke Torrent", for: .normal)
                self.executeButton.alpha = 1.0
                SimulationCache.shared.storeConfiguration(self.parameterManifest, forKey: "current")
                SimulationCache.shared.storeMetrics(metrics, forKey: "latest")
                let projectName = ProjectRepository.shared.fetchProjects().first?.name
                let record = SimulationRecord(projectName: projectName, configuration: self.parameterManifest, metrics: metrics)
                SimulationHistoryRepository.shared.appendRecord(record)
                self.updateStatisticsDisplay(with: metrics)
                self.animateSampleOutcomes(Array(allOutcomes.prefix(visualCount)))
            }
        }
    }

    private func animateSampleOutcomes(_ outcomes: [TorrentOutcome]) {
        animationQueue = outcomes
        animationIndex = 0
        playNextAnimation()
    }

    private func playNextAnimation() {
        guard animationIndex < animationQueue.count else {
            // Show final metrics dialog
            if let metrics = currentMetrics {
                showTorrentCompleteModal(metrics: metrics)
            }
            return
        }

        let outcome = animationQueue[animationIndex]
        animationIndex += 1

        // Update UI
        currentChainCounter.text = "Chain: \(outcome.torrentChainCount)"
        currentWinDisplay.text = "Win: \(NumericFormatter.currency(outcome.cumulativePrize))"
        multiplierLabel.text = "x\(outcome.peakChainMultiplier)"

        if let first = outcome.amplificationSequence.last {
            multiplierLabel.text = "x\(first)"
        }

        torrentTimeline.populate(chainPrizes: outcome.chainPrizes, multipliers: outcome.amplificationSequence)

        // Update grid with initial state
        let lattice = outcome.initialLatticeState.map { row in
            row.compactMap { GlyphToken(rawValue: $0) }
        }
        latticeGridView.refresh(with: lattice)
        latticeGridView.animateRefill()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.playNextAnimation()
        }
    }

    private func updateStatisticsDisplay(with metrics: MetricsManifest) {
        iterationCountLabel.text = "Iterations: \(NumericFormatter.compactCount(metrics.totalIterations))"

        updateQuickStat(index: 0, value: metrics.formattedMeanTorrentLength)
        updateQuickStat(index: 1, value: metrics.formattedBurstFrequency)
        updateQuickStat(index: 2, value: "\(metrics.peakTorrentLength)")

        currentChainCounter.text = "Chain: --"
        currentWinDisplay.text = "Win: --"
        multiplierLabel.text = "x1"
    }

    private func updateQuickStat(index: Int, value: String) {
        if let label = quickStatsStrip.viewWithTag(200 + index) as? UILabel {
            label.text = value
        }
    }

    private func showTorrentCompleteModal(metrics: MetricsManifest) {
        OrnateModal.present(
            in: view,
            title: "Torrent Complete",
            message: """
            \(NumericFormatter.compactCount(metrics.totalIterations)) iterations finished.

            Avg Chain: \(metrics.formattedMeanTorrentLength)
            Burst Rate (≥3): \(metrics.formattedBurstFrequency)
            Peak Chain: \(metrics.peakTorrentLength)
            Peak Win: \(NumericFormatter.currency(metrics.peakSingleIterationPrize))
            RTP: \(metrics.formattedReturnRatio)
            """,
            confirmTitle: "View Details",
            cancelTitle: "Dismiss",
            onConfirm: { [weak self] in
                guard let self = self else { return }
                if let tabBar = self.parent as? ArcaneTabBar {
                    // Navigate to metrics tab (portal index 1)
                    // Use KVC approach since portalTapped is private
                    if let button = tabBar.view.viewWithTag(1) as? UIButton {
                        button.sendActions(for: .touchUpInside)
                    }
                }
            }
        )
    }
}
