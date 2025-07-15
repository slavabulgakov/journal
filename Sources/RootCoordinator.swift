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
        let stack = [screenFactory.makeMainListView(coordinator: self), screenFactory.makeFoldersListView(coordinator: self, buttons: .add)]
        navigationController.setViewControllers(stack, animated: false)
    }
    
    func navigate(to note: Note) {
        let stack = [
            screenFactory.makeMainListView(coordinator: self),
            screenFactory.makeFoldersListView(coordinator: self, buttons: .add),
            screenFactory.makeEditNoteView(note, coordinator: self)
        ]
        navigationController.setViewControllers(stack, animated: false)
    }
}

extension RootCoordinator: MainListViewCoordinator {
    func showFoldersList() {
        navigationController.pushViewController(screenFactory.makeFoldersListView(coordinator: self, buttons: .add))
    }

    func showActionLinks() {
        navigationController.pushViewController(screenFactory.makeActionLinksView(coordinator: self))
    }

    func showTrash() {
        navigationController.pushViewController(screenFactory.makeTrashView(coordinator: self))
    }
}

extension RootCoordinator: ActionLinksListViewCoordinator {
    func show(_ actionLink: ActionLink) {
        let vc = screenFactory.makeActionLinkView(mode: .edit(actionLink), coordinator: self)
        navigationController.pushViewController(vc)
    }

    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        var coordinator: ActionLinkViewCoordinator!
        coordinator = ActionLinkViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] actionLink in
            if let actionLink {
                onFinish(actionLink)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: FoldersListViewCoordinator {
    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeNotesListView(folder, coordinator: self, buttons: .add))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeNotesListView(nil, coordinator: self, buttons: .add))
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        var coordinator: FolderViewCoordinator!
        coordinator = FolderViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, folder: folder, onFinish: { [weak self] folder in
            if let folder {
                onFinish(folder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: NotesListViewCoordinatorProtocol {
    func show(_ note: Note) {
        let vc = screenFactory.makeEditNoteView(note, coordinator: self)
        navigationController.pushViewController(vc)
    }
}

extension RootCoordinator: TrashViewCoordinator, SearchViewCoordinator, NoteViewCoordinatorProtocol, ActionLinkViewCoordinatorProtocol {}

#if DEBUG
extension RootCoordinator {
    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
#endif
