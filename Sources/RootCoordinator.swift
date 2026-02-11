import SwiftUI

@MainActor
final class RootCoordinator {
    let router = Router()
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    lazy var viewController: UIViewController = {
        let mainListViewModel = MainListViewModel(coordinator: self)
        let mainListView = MainListView(viewModel: mainListViewModel, coordinator: self)
        return router.makeViewController(content: mainListView, destination: { [weak self] screen in
            self?.destination(for: screen)
        })
    }()

    init(window: UIWindow, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        self.window = window
    }

    func start() {
        window.rootViewController = viewController
        router.reset(to: [.foldersList])
    }

    func navigate(to note: Note) {
        router.reset(to: [.foldersList, .note(.init(note))])
    }

    func navigateToMainListScreen() {
        router.reset(to: [])
    }

    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(serviceLocator: serviceLocator, viewController: viewController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    @ViewBuilder
    private func destination(for screen: Screen) -> some View {
        switch screen {
        case .foldersList:
            serviceLocator.make(factory: FoldersListScreen.init, parameters: self)
        case .actionLinks:
            let viewModel = serviceLocator.make(factory: ActionLinksListViewModel.init, parameters: self)
            serviceLocator.make(factory: ActionLinksListView.init, parameters: viewModel)
        case .actionLink(let entity):
            let actionLink = entity.object(from: serviceLocator)
            serviceLocator.make(factory: ActionLinkView.init, parameters: .edit(actionLink), self)
        case .trash:
            let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: self)
            serviceLocator.make(factory: TrashView.init, parameters: viewModel)
        case .notesList(let entity):
            let folder = entity.object(from: serviceLocator)
            serviceLocator.make(factory: NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
        case .allNotes:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
        case .notesFolder:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
        case .note(let entity):
            let note = entity.object(from: serviceLocator)
            let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, self)
            let noteViewModel = NoteViewModel(strategy)
            NoteView(viewModel: noteViewModel)
        case .transformConfigView:
            let viewModel = serviceLocator.make(factory: TransformConfigViewModel.init, parameters: self)
            TransformConfigView(viewModel: viewModel)
        default:
            UnexpectedScreen(screen)
        }
    }
}

extension RootCoordinator: MainListViewCoordinator {
    func showFoldersList() {
        router.push(.foldersList)
    }
    
    func showActionLinks() {
        router.push(.actionLinks)
    }
    
    func showTrash() {
        router.push(.trash)
    }

    func showImportContentView(_ externalContent: any ExternalContent) {
        var coordinator: ImportContentViewCoordinator!
        let onFinish: () -> Void = { [weak self] in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        }
        let serviceLocator = serviceLocator.newScope { sm in
            sm.register(service: externalContent as ExternalContent)
        }
        coordinator = serviceLocator.make(factory: ImportContentViewCoordinator.init, parameters: viewController, onFinish)
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: FoldersListScreenCoordinator {
    func showNotes(for folder: Folder) {
        router.push(.notesList(.init(folder)))
    }
    
    func showAllNotes() {
        router.push(Screen.allNotes)
    }
    
    func showNotesFolder() {
        router.push(Screen.notesFolder)
    }
    
    func showSettings(for folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        var coordinator: FolderSettingsViewCoordinator!
        coordinator = FolderSettingsViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, folder: folder, onFinish: { [weak self] folder in
            if let folder {
                onFinish(folder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: NotesListScreenCoordinator {
    func show(_ note: Note) {
        router.push(.note(.init(note)))
    }
    
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        var coordinator: NoteViewCoordinator!
        coordinator = NoteViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, folder: folder, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
    
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {
        var coordinator: FolderPickerViewCoordinator!
        coordinator = FolderPickerViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, onFinish: { [weak self] folder in
            if let pickedFolder = folder {
                onFinish(pickedFolder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: NoteViewCoordinatorProtocol {}
extension RootCoordinator: ActionLinksListViewCoordinator {
    func show(_ actionLink: ActionLink) {
        router.push(.actionLink(.init(actionLink)))
    }

    func showActionLinksGallery() {
        var coordinator: ActionLinksGalleryCoordinator!
        coordinator = serviceLocator.make(factory: ActionLinksGalleryCoordinator.init, parameters: viewController, { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
extension RootCoordinator: ActionLinkViewCoordinatorProtocol {}
extension RootCoordinator: TrashViewCoordinator {}
