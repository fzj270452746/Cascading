//
//  ProjectLibrarySanctuary.swift
//  Cascading
//
//  Workspace hub for saved projects, recent runs, exports, and insights.
//

import UIKit

final class ProjectLibrarySanctuary: UIViewController {

    private let exportService: RunExporting
    private let workspaceUseCase: WorkspaceLibraryUseCase

    private let scrollContainer = UIScrollView()
    private let contentStack = UIStackView()

    private let headerLabel = UILabel()
    private let projectListLabel = UILabel()
    private let historyListLabel = UILabel()
    private let insightLabel = UILabel()

    private let saveProjectButton = UIButton.ornatePill(title: "Save Current Project")
    private let exportJSONButton = UIButton.ornateCompact(title: "Export Latest JSON")
    private let exportCSVButton = UIButton.ornateCompact(title: "Export Latest CSV")
    private let refreshButton = UIButton.ornateCompact(title: "Refresh Workspace")

    init(environment: AppEnvironment = .default) {
        self.exportService = environment.exporting
        self.workspaceUseCase = WorkspaceLibraryUseCase(environment: environment)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaSpectrum.abyssBackground
        configureScrollContainer()
        configureHeader()
        configureActions()
        configureCards()
        refreshWorkspace()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshWorkspace()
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
        headerLabel.text = "Workspace Library"
        headerLabel.font = TypographyDeck.primaryTitle
        headerLabel.textColor = ChromaSpectrum.primaryText
        contentStack.addArrangedSubview(headerLabel)
    }

    private func configureActions() {
        saveProjectButton.addTarget(self, action: #selector(saveCurrentProject), for: .touchUpInside)
        exportJSONButton.addTarget(self, action: #selector(exportLatestJSON), for: .touchUpInside)
        exportCSVButton.addTarget(self, action: #selector(exportLatestCSV), for: .touchUpInside)
        refreshButton.addTarget(self, action: #selector(refreshWorkspaceAction), for: .touchUpInside)

        let stack = UIStackView.ornateColumn(spacing: DimensionAnchors.petiteSpacing)
        [saveProjectButton, exportJSONButton, exportCSVButton, refreshButton].forEach { stack.addArrangedSubview($0) }
        contentStack.addArrangedSubview(buildCard(title: "Workspace Actions", body: stack))
    }

    private func configureCards() {
        projectListLabel.numberOfLines = 0
        projectListLabel.font = TypographyDeck.body
        projectListLabel.textColor = ChromaSpectrum.subduedText

        historyListLabel.numberOfLines = 0
        historyListLabel.font = TypographyDeck.body
        historyListLabel.textColor = ChromaSpectrum.subduedText

        insightLabel.numberOfLines = 0
        insightLabel.font = TypographyDeck.body
        insightLabel.textColor = ChromaSpectrum.subduedText

        contentStack.addArrangedSubview(buildCard(title: "Saved Projects", body: projectListLabel))
        contentStack.addArrangedSubview(buildCard(title: "Recent History", body: historyListLabel))
        contentStack.addArrangedSubview(buildCard(title: "Latest Insight", body: insightLabel))
    }

    private func buildCard(title: String, body: UIView) -> UIView {
        let card = UIView()
        ComponentStyle.applyCardSurface(to: card)

        let titleLabel = UILabel.chromaLabel(text: title, font: TypographyDeck.tertiaryTitle, color: ChromaSpectrum.electricCyan)
        let stack = UIStackView.ornateColumn(spacing: DimensionAnchors.petiteSpacing)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(body)
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: DimensionAnchors.baseSpacing),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: DimensionAnchors.baseSpacing),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -DimensionAnchors.baseSpacing),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -DimensionAnchors.baseSpacing)
        ])

        return card
    }

    private func refreshWorkspace() {
        let snapshot = workspaceUseCase.snapshot()
        let projects = snapshot.projects
        projectListLabel.text = projects.isEmpty
            ? "No saved projects yet. Save the current configuration and latest metrics from here."
            : projects.prefix(5).map {
                let metricsText = $0.latestMetrics.map { " · Energy Ratio \($0.formattedReturnRatio)" } ?? ""
                return "• \($0.name) — \($0.configuration.summaryLine)\(metricsText)"
            }.joined(separator: "\n")

        let history = snapshot.history
        historyListLabel.text = history.isEmpty
            ? "No runs recorded yet. Execute a simulation to populate history."
            : history.prefix(5).map {
                let owner = $0.projectName ?? "Ad-hoc run"
                return "• \(owner) — Avg Depth \($0.metrics.formattedMeanDepth), Energy Ratio \($0.metrics.formattedReturnRatio)"
            }.joined(separator: "\n")

        insightLabel.text = snapshot.latestInsight?.combinedText ?? "Run a simulation to generate automated insights."
    }

    @objc private func saveCurrentProject() {
        let beforeCount = workspaceUseCase.snapshot().projects.count
        guard workspaceUseCase.saveCurrentProject(defaultNamePrefix: "Workspace") != nil else { return }
        let name = "Workspace \(beforeCount + 1)"
        refreshWorkspace()
        OrnateModal.present(in: view, title: "Project Saved", message: "Saved \(name) to the local workspace library.", confirmTitle: "OK")
    }

    @objc private func exportLatestJSON() {
        exportLatest(kind: .json)
    }

    @objc private func exportLatestCSV() {
        exportLatest(kind: .csv)
    }

    @objc private func refreshWorkspaceAction() {
        refreshWorkspace()
    }

    private func exportLatest(kind: ExportService.ExportKind) {
        guard let payload = workspaceUseCase.latestRunPayload() else {
            OrnateModal.present(in: view, title: "No Metrics Yet", message: "Run a simulation before exporting the latest result.", confirmTitle: "OK")
            return
        }

        guard let url = exportService.exportLatestRun(configuration: payload.configuration, metrics: payload.metrics, kind: kind) else {
            OrnateModal.present(in: view, title: "Export Failed", message: "Unable to generate the export file.", confirmTitle: "Dismiss")
            return
        }

        exportService.presentShareSheet(from: self, url: url)
    }
}
