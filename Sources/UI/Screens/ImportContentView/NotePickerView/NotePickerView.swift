import SwiftUI

struct NotePickerView: View {
    var content: UnderlyingNotesListViewModel.Content
    var coordinator: NotePickerCoordinator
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
