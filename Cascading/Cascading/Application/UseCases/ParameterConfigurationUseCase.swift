import Foundation

final class ParameterConfigurationUseCase {

    private let environment: AppEnvironment

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func save(_ configuration: SimulationConfig) {
        environment.cache.storeConfiguration(configuration, forKey: "current")
    }

    func defaultConfiguration() -> SimulationConfig {
        SimulationConfig()
    }
}

