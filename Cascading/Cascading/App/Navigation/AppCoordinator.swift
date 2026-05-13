import UIKit

final class AppCoordinator {

    private weak var window: UIWindow?
    private let environment: AppEnvironment

    init(window: UIWindow, environment: AppEnvironment = .default) {
        self.window = window
        self.environment = environment
    }

    func start() {
        let rootController = ArcaneTabBar(environment: environment)
        let navigationController = UINavigationController(rootViewController: rootController)
        navigationController.setNavigationBarHidden(true, animated: false)

        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
}
