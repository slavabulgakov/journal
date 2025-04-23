import UIKit

@MainActor
final class RootCoordinator {
    let navigationController: UINavigationController
    let screenFactory: ScreenFactory
    
    init(navigationController: UINavigationController, screenFactory: ScreenFactory) {
        self.navigationController = navigationController
        self.screenFactory = screenFactory
    }
    
    func start() {
        let stack = [screenFactory.makeMainListView(coordinator: self), screenFactory.makeFoldersListView()]
        navigationController.setViewControllers(stack, animated: false)
    }
    
    func show(_ note: Note) {
        let stack = [
            screenFactory.makeMainListView(coordinator: self),
            screenFactory.makeFoldersListView(),
            screenFactory.makeEditNoteView(note)
        ]
        navigationController.setViewControllers(stack, animated: false)
    }
}
