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
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel", systemImage: "xmark", action: coordinator.dismiss)
                }
            })
            .navigationTitle("Set template…")
            .notesSearchable(config: SearchAllNotesConfig(), contextProvider: contextProvider, onNoteTap: coordinator.select)
        }
    }

    struct NotesListScreen<Config: SearchNotesConfig>: View {
        var content: NotesListViewModel.Content
        var coordinator: FolderTemplatePickerCoordinator
        var config: Config
        var entityListenersManager: EntityListenersManager
        var contextProvider: ContextProvider
        var syncMonitor: SyncMonitor
        var persistentContainer: NSPersistentContainer
        var analytics: AnalyticsManagerProtocol

        var body: some View {
            NotesListView(
                content: content,
                swipeAction: .none,
                onTap: coordinator.select,
                entityListenersManager: entityListenersManager,
                contextProvider: contextProvider,
                syncMonitor: syncMonitor,
                persistentContainer: persistentContainer,
                analytics: analytics
            )
            .environment(
                \.emptyListOverlayContent,
                 EmptyListOverlayContent(
                    title: "No notes",
                    systemImage: "list.bullet"
                 )
            )
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel", systemImage: "xmark", action: coordinator.dismiss)
                }
            })
            .notesSearchable(config: config, contextProvider: contextProvider, onNoteTap: coordinator.select)
        }
    }

}
