import UIKit

@MainActor
final class RootCoordinator {
    let navigationController: UINavigationController
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()

    init(navigationController: UINavigationController, screenFactory: ScreenFactory) {
        self.navigationController = navigationController
        self.screenFactory = screenFactory
    }
    
    func start() {
        let stack = [ShareRootViewController(rootViewController: screenFactory.makeFoldersListView(coordinator: self))]
        navigationController.setViewControllers(stack, animated: false)
    }
}
