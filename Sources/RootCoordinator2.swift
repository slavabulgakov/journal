import SwiftUI

@MainActor
final class RootCoordinator2: ObservableObject {
    let navigator = NavigationStackCoordinator()
    let serviceLocator: ServiceLocator
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    lazy var viewController: UIViewController = {
        let mainListViewModel = MainListViewModel(coordinator: self)
        let mainListView = MainListView(viewModel: mainListViewModel)
        return navigator.makeViewController(content: mainListView, destination: { [weak self] screen in
            self?.destination(for: screen)
        })
    }()

    init(window: UIWindow, serviceLocator: ServiceLocator, screenFactory: ScreenFactory) {
        self.serviceLocator = serviceLocator
        self.window = window
        self.screenFactory = screenFactory
    }

    func start() {
        window.rootViewController = viewController
        navigator.push(.foldersList)
    }

    func navigate(to note: Note) {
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
            EmptyView()
        case .trash:
            EmptyView()
        case .importContentView:
            EmptyView()
        case .notesList(let folder):
            serviceLocator.make(factory: NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
        case .allNotes:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
        case .notesFolder:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
        case .note(let note):
            let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, self)
            let noteViewModel = NoteViewModel(strategy)
            NoteView(viewModel: noteViewModel)
        default:
            EmptyView()
        }
    }
}

extension RootCoordinator2: MainListViewCoordinator {
    func showFoldersList() {
        navigator.push(Screen.foldersList)
    }
    
    func showActionLinks() {
    }
    
    func showTrash() {

    }
    
    func showImportContentView(_ externalContent: any ExternalContent) {

    }
}

extension RootCoordinator2: FoldersListScreenCoordinator {
    func showNotes(for folder: Folder) {
        navigator.push(Screen.notesList(folder))
    }
    
    func showAllNotes() {
        navigator.push(Screen.allNotes)
    }
    
    func showNotesFolder() {
        navigator.push(Screen.notesFolder)
    }
    
    func showSettings(for folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        var coordinator: FolderSettingsViewCoordinator2!
        coordinator = FolderSettingsViewCoordinator2(viewController: window.rootViewController!, screenFactory: screenFactory, serviceLocator: serviceLocator, folder: folder, onFinish: { [weak self] folder in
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

extension RootCoordinator2: NotesListScreenCoordinator {
    func show(_ note: Note) {
        navigator.push(.note(note))
    }
    
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {

    }
    
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {

    }
}

extension RootCoordinator2: NoteViewCoordinatorProtocol {}
