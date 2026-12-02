import SwiftUI
import CoreData

enum ImportContentNotePicker {
    struct FoldersListScreen: View {
        var coordinator: ImportContentNotePickerCoordinator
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
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: coordinator.dismiss) {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.backward")
                            Text("Back")
                        }
                    }
                }
                ToolbarItem(placement: .automatic) {
                    Button("Cancel", action: coordinator.dismiss)
                }
            })
            .notesSearchable(config: SearchAllNotesConfig(), contextProvider: contextProvider, onNoteTap: {
                coordinator.select(EntityID($0))
            })
        }
    }

    struct NotesListScreen: View {
        var content: NotesListViewModel.Content
        var coordinator: ImportContentNotePickerCoordinator
        var entityListenersManager: EntityListenersManager
        var contextProvider: ContextProvider
        var syncMonitor: SyncMonitor
        var persistentContainer: NSPersistentContainer
        var analytics: AnalyticsManagerProtocol

        var body: some View {
            VStack {
                NotesListView(
                    content: content,
                    swipeAction: .none,
                    onTap: { coordinator.select(EntityID($0)) },
                    entityListenersManager: entityListenersManager,
                    contextProvider: contextProvider,
                    syncMonitor: syncMonitor,
                    persistentContainer: persistentContainer,
                    analytics: analytics
                )
                .toolbar(content: {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cancel", action: coordinator.dismiss)
                    }
                })
                .toolbar(content: {
                    ToolbarItem(placement: .bottomBar) {
                        Button("Create New Note", action: { coordinator.createNewNote(in: content.folder) })
                            .frame(maxWidth: .infinity)
                    }
                })
                .emptyListOverlayContent(title: "No notes", systemImage: "list.bullet")
            }
        }
    }
}
