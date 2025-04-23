import UIKit

@MainActor
final class RootCoordinator {
    private let navigationController: UINavigationController
    private let screenFactory: ScreenFactory
    
    init(navigationController: UINavigationController, screenFactory: ScreenFactory) {
        self.navigationController = navigationController
        self.screenFactory = screenFactory
    }
    
    func start() {
        let stack = [screenFactory.makeMainView(), screenFactory.makeFoldersListView()]
        navigationController.setViewControllers(stack, animated: false)
    }
}
