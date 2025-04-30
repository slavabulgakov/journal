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
        let stack = [screenFactory.makeMainListView(coordinator: self), screenFactory.makeFoldersListView(coordinator: self)]
        navigationController.setViewControllers(stack, animated: false)
    }
    
    func navigate(to note: Note) {
        let stack = [
            screenFactory.makeMainListView(coordinator: self),
            screenFactory.makeFoldersListView(coordinator: self),
            screenFactory.makeEditNoteView(note, coordinator: self)
        ]
        navigationController.setViewControllers(stack, animated: false)
    }
}
