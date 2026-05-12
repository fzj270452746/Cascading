//
//  ParameterConfigurationSanctuary.swift
//  Cascading
//
//  Settings sanctuary for adjusting all cascade simulation parameters.
//  Includes grid dimensions, elimination rules, multiplier modes, etc.
//

import UIKit

final class ParameterConfigurationSanctuary: UIViewController {

    private let scrollContainer = UIScrollView()
    private let contentStack = UIStackView()

    private let pageHeader = UILabel()

    // Parameter sections
    private var columnSpanStepper: ParameterStepperRow!
    private var rowDepthStepper: ParameterStepperRow!
    private var iterationCountStepper: ParameterStepperRow!
    private var baseWagerStepper: ParameterStepperRow!
    private var maxTorrentDepthStepper: ParameterStepperRow!

    private var eliminationRuleSegment: ParameterSegmentRow!
    private var replenishModeSegment: ParameterSegmentRow!
    private var amplificationKindSegment: ParameterSegmentRow!

    private var glyphWeightSliders: [GlyphToken: ParameterSliderRow] = [:]

    private let applyButton = UIButton(type: .custom)
    private let resetButton = UIButton(type: .custom)

    private var parameterManifest = ParameterManifest()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaSpectrum.abyssBackground
        configureScrollContainer()
        configureHeader()
        configureGridSection()
        configureIterationSection()
        configureRuleSection()
        configureGlyphWeightSection()
        configureActionButtons()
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
        pageHeader.text = "Parameter Configuration"
        pageHeader.font = TypographyDeck.primaryTitle
        pageHeader.textColor = ChromaSpectrum.primaryText
        contentStack.addArrangedSubview(pageHeader)
    }

    // MARK: - Grid Section
    private func configureGridSection() {
        let title = buildSectionTitle("Lattice Dimensions")

        columnSpanStepper = ParameterStepperRow(
            label: "Column Span",
            minValue: 3, maxValue: 8, step: 1,
            initialValue: parameterManifest.columnSpan
        ) { [weak self] value in
            self?.parameterManifest.columnSpan = Int(value)
        }

        rowDepthStepper = ParameterStepperRow(
            label: "Row Depth",
            minValue: 3, maxValue: 10, step: 1,
            initialValue: parameterManifest.rowDepth
        ) { [weak self] value in
            self?.parameterManifest.rowDepth = Int(value)
        }

        let card = buildCardContainer(containing: [title, columnSpanStepper, rowDepthStepper])
        contentStack.addArrangedSubview(card)
    }

    // MARK: - Iteration Section
    private func configureIterationSection() {
        let title = buildSectionTitle("Simulation Scope")

        iterationCountStepper = ParameterStepperRow(
            label: "Iteration Count",
            minValue: 100, maxValue: 1_000_000, step: 100,
            initialValue: parameterManifest.iterationCount
        ) { [weak self] value in
            self?.parameterManifest.iterationCount = Int(value)
        }

        baseWagerStepper = ParameterStepperRow(
            label: "Base Wager",
            minValue: 0.1, maxValue: 100, step: 0.1,
            initialValue: parameterManifest.baseWager,
            format: "%.1f"
        ) { [weak self] value in
            self?.parameterManifest.baseWager = value
        }

        maxTorrentDepthStepper = ParameterStepperRow(
            label: "Max Torrent Depth",
            minValue: 1, maxValue: 100, step: 1,
            initialValue: parameterManifest.maximumTorrentDepth
        ) { [weak self] value in
            self?.parameterManifest.maximumTorrentDepth = Int(value)
        }

        let card = buildCardContainer(containing: [title, iterationCountStepper, baseWagerStepper, maxTorrentDepthStepper])
        contentStack.addArrangedSubview(card)
    }

    // MARK: - Rule Section
    private func configureRuleSection() {
        let title = buildSectionTitle("Mechanics Rules")

        eliminationRuleSegment = ParameterSegmentRow(
            label: "Elimination Rule",
            options: EliminationRule.allCases.map(\.descriptor),
            initialIndex: 0
        ) { [weak self] index in
            self?.parameterManifest.eliminationRule = EliminationRule.allCases[index]
        }

        replenishModeSegment = ParameterSegmentRow(
            label: "Replenish Mode",
            options: ReplenishMode.allCases.map(\.descriptor),
            initialIndex: 0
        ) { [weak self] index in
            self?.parameterManifest.replenishMode = ReplenishMode.allCases[index]
        }

        amplificationKindSegment = ParameterSegmentRow(
            label: "Amplification Kind",
            options: AmplificationKind.allCases.map(\.descriptor),
            initialIndex: 1 // Progressive default
        ) { [weak self] index in
            self?.parameterManifest.amplificationKind = AmplificationKind.allCases[index]
        }

        let card = buildCardContainer(containing: [title, eliminationRuleSegment, replenishModeSegment, amplificationKindSegment])
        contentStack.addArrangedSubview(card)
    }

    // MARK: - Glyph Weights
    private func configureGlyphWeightSection() {
        let title = buildSectionTitle("Glyph Occurrence Weights")

        var rows: [UIView] = [title]

        for token in GlyphToken.allCases {
            let weight = parameterManifest.glyphOccurrenceWeights[token] ?? 0.1
            let slider = ParameterSliderRow(
                label: token.moniker,
                minValue: 0.0, maxValue: 1.0,
                initialValue: weight,
                color: token.chromaticHue
            ) { [weak self] value in
                self?.parameterManifest.glyphOccurrenceWeights[token] = value
            }
            glyphWeightSliders[token] = slider
            rows.append(slider)
        }

        let card = buildCardContainer(containing: rows)
        contentStack.addArrangedSubview(card)
    }

    // MARK: - Action Buttons
    private func configureActionButtons() {
        applyButton.setTitle("Apply Configuration", for: .normal)
        applyButton.titleLabel?.font = TypographyDeck.bodyLarge
        applyButton.setTitleColor(ChromaSpectrum.primaryText, for: .normal)
        applyButton.layer.cornerRadius = DimensionAnchors.pillRadius
        applyButton.clipsToBounds = true
        applyButton.translatesAutoresizingMaskIntoConstraints = false
        applyButton.heightAnchor.constraint(equalToConstant: DimensionAnchors.primaryButtonHeight).isActive = true
        applyButton.addTarget(self, action: #selector(applyConfiguration), for: .touchUpInside)

        let gradient = CAGradientLayer.chromaticFlow(
            within: CGRect(x: 0, y: 0, width: 300, height: DimensionAnchors.primaryButtonHeight),
            colors: ChromaSpectrum.successGradientPair
        )
        gradient.name = "applyGradient"
        applyButton.layer.insertSublayer(gradient, at: 0)

        resetButton.setTitle("Restore Defaults", for: .normal)
        resetButton.titleLabel?.font = TypographyDeck.body
        resetButton.setTitleColor(ChromaSpectrum.subduedText, for: .normal)
        resetButton.backgroundColor = ChromaSpectrum.deepCardBackground
        resetButton.layer.cornerRadius = DimensionAnchors.subtleRadius
        resetButton.layer.borderWidth = 1
        resetButton.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        resetButton.translatesAutoresizingMaskIntoConstraints = false
        resetButton.heightAnchor.constraint(equalToConstant: DimensionAnchors.compactButtonHeight).isActive = true
        resetButton.addTarget(self, action: #selector(resetConfiguration), for: .touchUpInside)

        let buttonStack = UIStackView.ornateColumn(spacing: DimensionAnchors.petiteSpacing)
        buttonStack.addArrangedSubview(applyButton)
        buttonStack.addArrangedSubview(resetButton)

        contentStack.addArrangedSubview(buttonStack)
    }

    // MARK: - Actions
    @objc private func applyConfiguration() {
        SimulationCache.shared.storeConfiguration(parameterManifest, forKey: "current")
        NotificationCenter.default.post(name: .configurationDidUpdate, object: parameterManifest)

        OrnateModal.present(
            in: view,
            title: "Configuration Saved",
            message: "Parameters have been saved. Return to the Torrent tab to run a new simulation with these settings.",
            confirmTitle: "Got It"
        )
    }

    @objc private func resetConfiguration() {
        parameterManifest = ParameterManifest()

        columnSpanStepper.reset(to: parameterManifest.columnSpan)
        rowDepthStepper.reset(to: parameterManifest.rowDepth)
        iterationCountStepper.reset(to: parameterManifest.iterationCount)
        baseWagerStepper.reset(to: parameterManifest.baseWager)
        maxTorrentDepthStepper.reset(to: parameterManifest.maximumTorrentDepth)
        eliminationRuleSegment.reset(to: 0)
        replenishModeSegment.reset(to: 0)
        amplificationKindSegment.reset(to: 1)

        for (token, slider) in glyphWeightSliders {
            let weight = parameterManifest.glyphOccurrenceWeights[token] ?? 0.1
            slider.reset(to: weight)
        }

        OrnateModal.present(
            in: view,
            title: "Defaults Restored",
            message: "All parameters have been reset to their default values.",
            confirmTitle: "OK"
        )
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        applyButton.layer.sublayers?.first(where: { $0.name == "applyGradient" })?.frame = applyButton.bounds
    }

    // MARK: - Helpers
    private func buildSectionTitle(_ text: String) -> UILabel {
        UILabel.chromaLabel(text: text, font: TypographyDeck.tertiaryTitle, color: ChromaSpectrum.electricCyan)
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
}

// MARK: - Parameter Control Rows

private final class ParameterStepperRow: UIView {

    private let labelView = UILabel()
    private let valueLabel = UILabel()
    private let decrementButton = UIButton(type: .custom)
    private let incrementButton = UIButton(type: .custom)

    private var currentValue: Double
    private let minValue: Double
    private let maxValue: Double
    private let step: Double
    private let format: String
    private let onChange: (Double) -> Void

    init(label: String, minValue: Double, maxValue: Double, step: Double,
         initialValue: Int, format: String = "%d",
         onChange: @escaping (Double) -> Void) {
        self.minValue = minValue
        self.maxValue = maxValue
        self.step = step
        self.currentValue = Double(initialValue)
        self.format = format
        self.onChange = onChange
        super.init(frame: .zero)
        configureLayout(label: label)
    }

    init(label: String, minValue: Double, maxValue: Double, step: Double,
         initialValue: Double, format: String = "%.2f",
         onChange: @escaping (Double) -> Void) {
        self.minValue = minValue
        self.maxValue = maxValue
        self.step = step
        self.currentValue = initialValue
        self.format = format
        self.onChange = onChange
        super.init(frame: .zero)
        configureLayout(label: label)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func configureLayout(label: String) {
        labelView.text = label
        labelView.font = TypographyDeck.bodySmall
        labelView.textColor = ChromaSpectrum.primaryText

        valueLabel.font = TypographyDeck.statSmall
        valueLabel.textColor = ChromaSpectrum.electricCyan
        valueLabel.textAlignment = .right
        updateDisplay()

        [decrementButton, incrementButton].forEach { button in
            button.titleLabel?.font = TypographyDeck.bodyLarge
            button.setTitleColor(ChromaSpectrum.electricCyan, for: .normal)
            button.backgroundColor = ChromaSpectrum.voidSurface
            button.layer.cornerRadius = DimensionAnchors.subtleRadius
            button.layer.borderWidth = 1
            button.layer.borderColor = ChromaSpectrum.electricCyan.withAlphaComponent(0.3).cgColor
            button.widthAnchor.constraint(equalToConstant: 36).isActive = true
            button.heightAnchor.constraint(equalToConstant: 32).isActive = true
        }
        decrementButton.setTitle("−", for: .normal)
        incrementButton.setTitle("+", for: .normal)

        decrementButton.addTarget(self, action: #selector(decrement), for: .touchUpInside)
        incrementButton.addTarget(self, action: #selector(increment), for: .touchUpInside)

        let row = UIStackView.ornateRow(spacing: DimensionAnchors.tinySpacing)
        row.translatesAutoresizingMaskIntoConstraints = false
        row.addArrangedSubview(labelView)
        row.addArrangedSubview(UIView())
        row.addArrangedSubview(valueLabel)
        row.addArrangedSubview(decrementButton)
        row.addArrangedSubview(incrementButton)

        labelView.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        valueLabel.setContentHuggingPriority(.required, for: .horizontal)

        addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor),
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func updateDisplay() {
        if format.contains("d") {
            valueLabel.text = String(format: format, Int(currentValue))
        } else {
            valueLabel.text = String(format: format, currentValue)
        }
    }

    @objc private func decrement() {
        currentValue = max(minValue, currentValue - step)
        updateDisplay()
        onChange(currentValue)
    }

    @objc private func increment() {
        currentValue = min(maxValue, currentValue + step)
        updateDisplay()
        onChange(currentValue)
    }

    func reset(to value: Int) {
        currentValue = Double(value)
        updateDisplay()
    }

    func reset(to value: Double) {
        currentValue = value
        updateDisplay()
    }
}

private final class ParameterSliderRow: UIView {

    private let labelView = UILabel()
    private let slider = UISlider()
    private let valueLabel = UILabel()
    private let onChange: (Double) -> Void

    init(label: String, minValue: Float, maxValue: Float, initialValue: Double,
         color: UIColor, onChange: @escaping (Double) -> Void) {
        self.onChange = onChange
        super.init(frame: .zero)
        configureLayout(label: label, minValue: minValue, maxValue: maxValue, initialValue: initialValue, color: color)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func configureLayout(label: String, minValue: Float, maxValue: Float, initialValue: Double, color: UIColor) {
        labelView.text = label
        labelView.font = TypographyDeck.bodySmall
        labelView.textColor = ChromaSpectrum.primaryText

        slider.minimumValue = minValue
        slider.maximumValue = maxValue
        slider.value = Float(initialValue)
        slider.minimumTrackTintColor = color
        slider.maximumTrackTintColor = ChromaSpectrum.hairlineBorder
        slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)

        valueLabel.font = TypographyDeck.caption
        valueLabel.textColor = color
        valueLabel.textAlignment = .right
        valueLabel.text = String(format: "%.3f", initialValue)
        valueLabel.widthAnchor.constraint(equalToConstant: 48).isActive = true

        let row = UIStackView.ornateRow(spacing: DimensionAnchors.tinySpacing)
        row.translatesAutoresizingMaskIntoConstraints = false
        row.addArrangedSubview(labelView)
        row.addArrangedSubview(slider)
        row.addArrangedSubview(valueLabel)

        labelView.widthAnchor.constraint(equalToConstant: 90).isActive = true

        addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor),
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @objc private func sliderChanged() {
        let value = Double(slider.value)
        valueLabel.text = String(format: "%.3f", value)
        onChange(value)
    }

    func reset(to value: Double) {
        slider.value = Float(value)
        valueLabel.text = String(format: "%.3f", value)
    }
}

private final class ParameterSegmentRow: UIView {

    private let labelView = UILabel()
    private let segmentedControl: UISegmentedControl
    private let onChange: (Int) -> Void

    init(label: String, options: [String], initialIndex: Int, onChange: @escaping (Int) -> Void) {
        self.onChange = onChange
        segmentedControl = UISegmentedControl(items: options)
        super.init(frame: .zero)
        configureLayout(label: label, initialIndex: initialIndex)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func configureLayout(label: String, initialIndex: Int) {
        labelView.text = label
        labelView.font = TypographyDeck.bodySmall
        labelView.textColor = ChromaSpectrum.primaryText

        segmentedControl.selectedSegmentIndex = initialIndex
        segmentedControl.selectedSegmentTintColor = ChromaSpectrum.electricCyan.withAlphaComponent(0.3)
        segmentedControl.setTitleTextAttributes([.foregroundColor: ChromaSpectrum.primaryText, .font: TypographyDeck.caption], for: .normal)
        segmentedControl.setTitleTextAttributes([.foregroundColor: ChromaSpectrum.electricCyan, .font: TypographyDeck.caption], for: .selected)
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)

        if #available(iOS 14.0, *) {
            // iOS 14+ supported
        }

        let stack = UIStackView.ornateColumn(spacing: DimensionAnchors.tinySpacing)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(labelView)
        stack.addArrangedSubview(segmentedControl)

        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @objc private func segmentChanged() {
        onChange(segmentedControl.selectedSegmentIndex)
    }

    func reset(to index: Int) {
        segmentedControl.selectedSegmentIndex = index
    }
}

extension Notification.Name {
    static let configurationDidUpdate = Notification.Name("com.cascading.configurationDidUpdate")
}
