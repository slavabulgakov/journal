import SwiftUI

@MainActor
final class RootCoordinator2: ObservableObject {
    @Published var path = NavigationPath()
    let serviceLocator: ServiceLocator
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    let window: UIWindow

    init(window: UIWindow, serviceLocator: ServiceLocator, screenFactory: ScreenFactory) {
        self.serviceLocator = serviceLocator
        self.window = window
        self.screenFactory = screenFactory
    }

    func start() {
        let rootView = RootView2(coordinator: self) {
            let mainListViewModel = MainListViewModel(coordinator: self)
            return MainListView(viewModel: mainListViewModel)
        }
        window.rootViewController = UIHostingController(rootView: rootView)
    }

    func navigate(to note: Note) {
    }

#if DEBUG
    func showDebugPanel() {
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
            serviceLocator.make(factory: NotesListScreen.init, parameters: .folder(folder), self)
        }
    }

    struct RootView2<Content: View>: View {
        @ObservedObject var coordinator: RootCoordinator2
        var content: Content

        init(coordinator: RootCoordinator2, @ViewBuilder content: () -> Content) {
            self.coordinator = coordinator
            self.content = content()
        }

        var body: some View {
            NavigationStack(path: $coordinator.path) {
                content
                    .navigationDestination(for: Screen.self) { screen in
                        coordinator.destination(for: screen)
                    }
            }
        }
    }
}

extension RootCoordinator2: MainListViewCoordinator {
    func showFoldersList() {
        path.append(Screen.foldersList)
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
        path.append(Screen.notesList(folder))
    }
    
    func showAllNotes() {

    }
    
    func showNotesFolder() {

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

    }
    
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {

    }
    
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {

    }
}

enum Screen: Hashable {
    case foldersList
    case actionLinks
    case trash
    case importContentView
    case notesList(Folder)
}
