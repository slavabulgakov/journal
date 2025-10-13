import UIKit

@MainActor
final class RootCoordinator {
    let navigationController: UINavigationController
    let screenFactory: ScreenFactory
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, serviceLocator: ServiceLocator) {
        self.navigationController = navigationController
        self.screenFactory = screenFactory
        self.serviceLocator = serviceLocator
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

    func showImportContentView(_ externalContent: ExternalContent) {
        var coordinator: ImportContentViewCoordinator!
        let onFinish: () -> Void = { [weak self] in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        }
        let serviceLocator = serviceLocator.newScope { sm in
            sm.register(service: externalContent as ExternalContent)
        }
        coordinator = serviceLocator.make(factory: ImportContentViewCoordinator.init, parameters: navigationController, onFinish)
        childCoordinators.append(coordinator)
        coordinator.start()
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
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: FoldersListViewCoordinator {
    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeNotesListView(.folder(folder), coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeNotesListView(.allNotes, coordinator: self))
    }

    func showNotesFolder() {
        navigationController.pushViewController(screenFactory.makeNotesListView(.notes, coordinator: self))
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        var coordinator: FolderViewCoordinator!
        coordinator = FolderViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, folder: folder, onFinish: { [weak self] folder in
            if let folder {
                onFinish(folder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func dismiss() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }
}

extension RootCoordinator: NotesListViewCoordinatorProtocol {
    func show(_ note: Note) {
        let vc = screenFactory.makeEditNoteView(note, coordinator: self)
        navigationController.pushViewController(vc)
    }

    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {
        var coordinator: FolderPickerViewCoordinator!
        coordinator = FolderPickerViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, onFinish: { [weak self] folder in
            if let pickedFolder = folder {
                onFinish(pickedFolder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        var coordinator: NoteViewCoordinator!
        coordinator = NoteViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, folder: folder, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: SearchViewCoordinator {
    func select(_ note: Note) {
        show(note)
    }
}

extension RootCoordinator: TrashViewCoordinator, NoteViewCoordinatorProtocol, ActionLinkViewCoordinatorProtocol {}

#if DEBUG
extension RootCoordinator {
    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
#endif
