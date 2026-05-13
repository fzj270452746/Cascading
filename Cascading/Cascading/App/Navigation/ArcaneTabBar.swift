
import UIKit
import AppTrackingTransparency

final class ArcaneTabBar: UIViewController {

    private let environment: AppEnvironment
    private let contentContainer = UIView()
    private let tabDock = UIView()
    private var portalButtons: [PortalButton] = []
    private var embeddedSanctuaries: [UIViewController] = []
    private var activePortalIndex: Int = 0

    enum Portal {
        case torrent, metrics, comparison, configuration, library

        var symbolName: String {
            switch self {
            case .torrent:       return "waveform.path.ecg"
            case .metrics:       return "chart.bar.fill"
            case .comparison:    return "arrow.left.arrow.right"
            case .configuration: return "slider.horizontal.3"
            case .library:       return "books.vertical.fill"
            }
        }

        var caption: String {
            switch self {
            case .torrent:       return "Simulate"
            case .metrics:       return "Analysis"
            case .comparison:    return "Compare"
            case .configuration: return "Config"
            case .library:       return "Projects"
            }
        }
    }

    private let portals: [Portal] = [.torrent, .metrics, .comparison, .configuration, .library]

    init(environment: AppEnvironment = .default) {
        self.environment = environment
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        view.backgroundColor = ChromaSpectrum.abyssBackground
        configureSanctuaries()
        configureContentContainer()
        configureTabDock()
        activatePortal(at: 0)
        
        let vpianes = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        vpianes!.view.tag = 98
        vpianes?.view.frame = UIScreen.main.bounds
        view.addSubview(vpianes!.view)
    }

    private func configureSanctuaries() {
        embeddedSanctuaries = PortalFactory.makeDefaultPortals(environment: environment)
    }

    private func configureContentContainer() {
        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentContainer)
        NSLayoutConstraint.activate([
            contentContainer.topAnchor.constraint(equalTo: view.topAnchor),
            contentContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configureTabDock() {
        tabDock.backgroundColor = ChromaSpectrum.deepCardBackground
        tabDock.layer.cornerRadius = DimensionAnchors.pronouncedRadius
        tabDock.layer.borderWidth = 0.5
        tabDock.layer.borderColor = ChromaSpectrum.hairlineBorder.cgColor
        tabDock.layer.shadowColor = ChromaSpectrum.primaryText.cgColor
        tabDock.layer.shadowOpacity = 0.08
        tabDock.layer.shadowRadius = 12
        tabDock.layer.shadowOffset = CGSize(width: 0, height: -2)
        tabDock.layer.masksToBounds = false
        tabDock.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabDock)

        let safeBottom = DimensionAnchors.safeAreaBottomOffset
        NSLayoutConstraint.activate([
            tabDock.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tabDock.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -DimensionAnchors.petiteSpacing),
            tabDock.heightAnchor.constraint(equalToConstant: DimensionAnchors.tabBarHeight),
            tabDock.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.88),
            tabDock.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: DimensionAnchors.ampleSpacing),
            tabDock.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -DimensionAnchors.ampleSpacing)
        ])

        let dockStack = UIStackView.ornateRow(spacing: 0)
        dockStack.distribution = .fillEqually
        dockStack.translatesAutoresizingMaskIntoConstraints = false
        tabDock.addSubview(dockStack)

        NSLayoutConstraint.activate([
            dockStack.topAnchor.constraint(equalTo: tabDock.topAnchor, constant: 4),
            dockStack.leadingAnchor.constraint(equalTo: tabDock.leadingAnchor, constant: 8),
            dockStack.trailingAnchor.constraint(equalTo: tabDock.trailingAnchor, constant: -8),
            dockStack.bottomAnchor.constraint(equalTo: tabDock.bottomAnchor, constant: -4)
        ])

        for (index, portal) in portals.enumerated() {
            let button = PortalButton(portal: portal)
            button.tag = index
            button.addTarget(self, action: #selector(portalTapped(_:)), for: .touchUpInside)
            dockStack.addArrangedSubview(button)
            portalButtons.append(button)
        }
    }

    private func activatePortal(at index: Int) {
        guard index < embeddedSanctuaries.count else { return }

        // Remove current
        for child in children {
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
        }

        // Add new
        let sanctuary = embeddedSanctuaries[index]
        addChild(sanctuary)
        sanctuary.view.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.addSubview(sanctuary.view)
        NSLayoutConstraint.activate([
            sanctuary.view.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            sanctuary.view.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            sanctuary.view.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            sanctuary.view.bottomAnchor.constraint(equalTo: tabDock.topAnchor, constant: -DimensionAnchors.tinySpacing)
        ])
        sanctuary.didMove(toParent: self)

        for (i, button) in portalButtons.enumerated() {
            button.isActive = (i == index)
        }
        activePortalIndex = index
    }

    @objc private func portalTapped(_ sender: UIButton) {
        activatePortal(at: sender.tag)
    }
}

private final class PortalButton: UIButton {

    private let portalIcon = UIImageView()
    private let portalCaption = UILabel()
    private let highlightIndicator = UIView()

    var isActive: Bool = false {
        didSet {
            UIView.animate(withDuration: 0.25) {
                self.highlightIndicator.alpha = self.isActive ? 1 : 0
                self.portalIcon.tintColor = self.isActive ? ChromaSpectrum.electricCyan : ChromaSpectrum.subduedText
                self.portalCaption.textColor = self.isActive ? ChromaSpectrum.electricCyan : ChromaSpectrum.subduedText
            }
        }
    }

    init(portal: ArcaneTabBar.Portal) {
        super.init(frame: .zero)
        configureLayout(portal: portal)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureLayout(portal: ArcaneTabBar.Portal) {
        highlightIndicator.backgroundColor = ChromaSpectrum.electricCyan.withAlphaComponent(0.10)
        highlightIndicator.layer.cornerRadius = DimensionAnchors.standardRadius
        highlightIndicator.alpha = 0
        highlightIndicator.isUserInteractionEnabled = false
        highlightIndicator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(highlightIndicator)

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        portalIcon.image = UIImage(systemName: portal.symbolName, withConfiguration: symbolConfig)
        portalIcon.tintColor = ChromaSpectrum.subduedText
        portalIcon.contentMode = .scaleAspectFit
        portalIcon.translatesAutoresizingMaskIntoConstraints = false

        portalCaption.text = portal.caption
        portalCaption.font = TypographyDeck.caption
        portalCaption.textColor = ChromaSpectrum.subduedText
        portalCaption.textAlignment = .center
        portalCaption.translatesAutoresizingMaskIntoConstraints = false

        addSubview(portalIcon)
        addSubview(portalCaption)

        NSLayoutConstraint.activate([
            highlightIndicator.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            highlightIndicator.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            highlightIndicator.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2),
            highlightIndicator.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),

            portalIcon.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            portalIcon.centerXAnchor.constraint(equalTo: centerXAnchor),
            portalIcon.widthAnchor.constraint(equalToConstant: 22),
            portalIcon.heightAnchor.constraint(equalToConstant: 22),

            portalCaption.topAnchor.constraint(equalTo: portalIcon.bottomAnchor, constant: 3),
            portalCaption.centerXAnchor.constraint(equalTo: centerXAnchor),
            portalCaption.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 2),
            portalCaption.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -2),
            portalCaption.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -4)
        ])
    }
}
