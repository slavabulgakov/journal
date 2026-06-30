import SwiftUI

struct RootTabView: View {
    @ObservedObject var router: Router
    @ObservedObject var recentActionsRouter: Router
    var serviceLocator: ServiceLocator
    var coordinator: RootCoordinator

    var body: some View {
        TabView {
            let recentActionsViewModel = serviceLocator.make(factory: RecentActionsViewModel.init, parameters: coordinator)
            NavigationStack(path: $recentActionsRouter.path) {
                RecentActionsScreen(viewModel: recentActionsViewModel)
                    .navigationDestination(for: Screen.self, destination: destination)
            }
            .tabItem { Label("Recent actions", systemImage: "clock.fill") }

            let mainListViewModel = MainListViewModel(coordinator: coordinator)
            NavigationStack(path: $router.path) {
                MainListView(viewModel: mainListViewModel, coordinator: coordinator)
                    .navigationDestination(for: Screen.self, destination: destination)
            }
            .tabItem { Label("Notes", systemImage: "list.bullet") }
        }
    }

    @ViewBuilder
    private func destination(for screen: Screen) -> some View {
        switch screen {
        case .foldersList:
            serviceLocator.make(factory: FoldersListScreen.init, parameters: coordinator)
        case .customFieldDefinitions:
            let viewModel = serviceLocator.make(factory: CustomFieldDefinitionsListViewModel.init, parameters: coordinator)
            serviceLocator.make(factory: CustomFieldDefinitionsListView.init, parameters: viewModel)
        case .recentActions:
            let viewModel = serviceLocator.make(factory: RecentActionsViewModel.init, parameters: coordinator)
            RecentActionsScreen(viewModel: viewModel)
        case .callerIDSettings:
            CallerIDSettingsView()
        case .customFieldDefinition(let entity):
            serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .edit(entity), coordinator)
        case .trash:
            let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: coordinator)
            serviceLocator.make(factory: TrashView.init, parameters: viewModel)
        case .notesList(let entity):
            let config = serviceLocator.make(factory: SearchRegularFolderConfig.init, parameters: entity)
            serviceLocator.make(factory: NotesListScreen.init, parameters: .folder(entity), coordinator, config)
        case .allNotes:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .allNotes, coordinator, SearchAllNotesConfig())
        case .notesFolder:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .notes, coordinator, SearchNotesFolderConfig())
        case .note(let entity):
            let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: entity, coordinator)
            let noteViewModel = NoteViewModel(strategy)
            NoteView(viewModel: noteViewModel)
                .toolbar(.hidden, for: .tabBar)
        default:
            UnexpectedScreen(screen)
        }
    }
}
