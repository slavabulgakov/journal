import SwiftUI

enum FolderTemplatePicker {
    struct FoldersListView: View {
        var coordinator: FolderTemplatePickerCoordinator
        var contextProvider: ContextProvider

        var body: some View {
            UnderlyingFoldersListView(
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
        }
    }

    struct NotesListView: View {
        var content: UnderlyingNotesListViewModel.Content
        var coordinator: FolderTemplatePickerCoordinator
        var entityListenersManager: EntityListenersManager
        var contextProvider: ContextProvider

        var body: some View {
            UnderlyingNotesListView(
                content: content,
                swipeAction: .none,
                onTap: coordinator.select,
                entityListenersManager: entityListenersManager,
                contextProvider: contextProvider
            )
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel", action: coordinator.dismiss)
                }
            })
        }
    }

}
