import SwiftUI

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
        }
    }

    struct NotesListScreen: View {
        var content: NotesListViewModel.Content
        var coordinator: FolderTemplatePickerCoordinator
        var entityListenersManager: EntityListenersManager
        var contextProvider: ContextProvider

        var body: some View {
            NotesListView(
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
