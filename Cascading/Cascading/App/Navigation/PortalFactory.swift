import UIKit

enum PortalFactory {

    static func makeDefaultPortals(environment: AppEnvironment) -> [UIViewController] {
        [
            TorrentSimulatorSanctuary(environment: environment),
            MetricsDashboardSanctuary(environment: environment),
            SpectrumComparisonSanctuary(environment: environment),
            ParameterConfigurationSanctuary(environment: environment),
            ProjectLibrarySanctuary(environment: environment)
        ]
    }
}
