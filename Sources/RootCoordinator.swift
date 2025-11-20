import SwiftUI
import CoreData

@MainActor
final class RootCoordinator: ObservableObject {
    let navigator = NavigationStackCoordinator()
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    lazy var viewController: UIViewController = {
        let mainListViewModel = MainListViewModel(coordinator: self)
        let mainListView = MainListView(viewModel: mainListViewModel)
        return navigator.makeViewController(content: mainListView, destination: { [weak self] screen in
            self?.destination(for: screen)
        })
    }()
    private var screenBuilder: ScreenBuilder

    init(window: UIWindow, serviceLocator: ServiceLocator, screenBuilder: ScreenBuilder) {
        self.serviceLocator = serviceLocator
        self.window = window
        self.screenBuilder = screenBuilder
    }

    func start() {
        window.rootViewController = viewController
        navigator.reset(to: .foldersList)
    }

    func navigate(to note: Note) {
        navigator.push(.note(note.objectID))
    }

#if DEBUG
    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(serviceLocator: serviceLocator, viewController: viewController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
#endif

    @ViewBuilder
    private func destination(for screen: Screen) -> some View {
        switch screen {
        case .foldersList:
            serviceLocator.make(factory: FoldersListScreen.init, parameters: self)
        case .actionLinks:
            let viewModel = serviceLocator.make(factory: ActionLinksListViewModel.init, parameters: self)
            ActionLinksListView(viewModel: viewModel)
        case .actionLink(let id):
            screenBuilder.makeScreen(id: id, map: ActionLinkViewModel.Mode.edit, factory: ActionLinkView.init, parameters: self)
        case .trash:
            let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: self)
            TrashView(viewModel: viewModel)
        case .notesList(let id):
            screenBuilder.makeScreen(id: id) { (folder: Folder) -> NotesListScreen in
                serviceLocator.make(factory: NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
            }
        case .allNotes:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
        case .notesFolder:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
        case .note(let id):
            screenBuilder.makeScreen(id: id) { (note: Note) -> NoteView in
                let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, self)
                let noteViewModel = NoteViewModel(strategy)
                return NoteView(viewModel: noteViewModel)
            }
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
        navigator.push(.foldersList)
    }
    
    func showActionLinks() {
        navigator.push(.actionLinks)
    }
    
    func showTrash() {
        navigator.push(.trash)
    }

    func showImportContentView(_ externalContent: any ExternalContent) {
        var coordinator: ImportContentViewCoordinator!
        let onFinish: () -> Void = { [weak self] in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        }
        let serviceLocator = serviceLocator.newScope { sm in
            sm.register(service: externalContent as ExternalContent)
            sm.register(service: onFinish)
        }
        coordinator = serviceLocator.make(factory: ImportContentViewCoordinator.init, parameters: viewController, onFinish)
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: FoldersListScreenCoordinator {
    func showNotes(for folder: Folder) {
        navigator.push(.notesList(folder.objectID))
    }
    
    func showAllNotes() {
        navigator.push(Screen.allNotes)
    }
    
    func showNotesFolder() {
        navigator.push(Screen.notesFolder)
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
        navigator.push(.note(note.objectID))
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
        navigator.push(.actionLink(actionLink.objectID))
    }
}
extension RootCoordinator: ActionLinkViewCoordinatorProtocol {}
extension RootCoordinator: TrashViewCoordinator {}
