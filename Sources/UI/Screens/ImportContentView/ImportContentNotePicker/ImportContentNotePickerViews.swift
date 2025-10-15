import SwiftUI

enum ImportContentNotePicker {
    struct FoldersListView: View {
        var coordinator: ImportContentNotePickerCoordinator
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
        }
    }

    struct NotesListView: View {
        var content: UnderlyingNotesListViewModel.Content
        var coordinator: ImportContentNotePickerCoordinator
        var entityListenersManager: EntityListenersManager
        var contextProvider: ContextProvider

        var body: some View {
            VStack {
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
                Button("Create New Note", action: { coordinator.createNewNote(in: content.folder) })
            }
        }
    }
}
