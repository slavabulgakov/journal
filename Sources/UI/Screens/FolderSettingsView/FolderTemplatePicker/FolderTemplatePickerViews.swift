import SwiftUI
import CoreData

enum FolderTemplatePicker {
    struct FoldersListScreen: View {
        var coordinator: FolderTemplatePickerCoordinator
        var contextProvider: ContextProvider

        var body: some View {
            FoldersListView(
                swipeAction: .none,
                onTap: coordinator.showNotes,
                onTapAllNotes: coordinator.showAllNotes,
                onTapNotes: coordinator.showNotesFolder,
                contextProvider: contextProvider
            )
            .toolbar(content: {
                ToolbarItem(placement: .automatic) {
                    Button("Cancel", action: coordinator.dismiss)
                }
            })
            .modifier(SearchNotesModifier(factory: SearchAllNotesFetchRequestFactory(), contextProvider: contextProvider, onTapNote: coordinator.select))
        }
    }

    struct NotesListScreen<Factory: SearchNotesFetchRequestFactory>: View {
        var content: NotesListViewModel.Content
        var coordinator: FolderTemplatePickerCoordinator
        var factory: Factory
        var entityListenersManager: EntityListenersManager
        var contextProvider: ContextProvider
        var syncMonitor: SyncMonitor
        var persistentContainer: NSPersistentContainer

        var body: some View {
            NotesListView(
                content: content,
                swipeAction: .none,
                onTap: coordinator.select,
                entityListenersManager: entityListenersManager,
                contextProvider: contextProvider,
                syncMonitor: syncMonitor,
                persistentContainer: persistentContainer
            )
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel", action: coordinator.dismiss)
                }
            })
            .modifier(SearchNotesModifier(factory: factory, contextProvider: contextProvider, onTapNote: coordinator.select))
        }
    }

}
