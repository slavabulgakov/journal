import SwiftUI

struct AllNotesTabNavigationStack: View {
    @ObservedObject var navigationState: NavigationState<AllNotesTabScreen>
    var coordinator: AllNotesTabCoordinator
    let serviceLocator: ServiceLocator

    var body: some View {
        NavigationStack(path: $navigationState.path) {
            serviceLocator.make(factory: FoldersListScreen.init, parameters: coordinator)
                .navigationDestination(for: AllNotesTabScreen.self, destination: {
                    destination(for: $0, serviceLocator: serviceLocator, coordinator: coordinator)
                })
        }
    }

    @ViewBuilder
    private func destination(for screen: AllNotesTabScreen, serviceLocator: ServiceLocator, coordinator: AllNotesTabCoordinator) -> some View {
        switch screen {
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
        default:
            UnexpectedScreen(screen)
        }
    }
}
