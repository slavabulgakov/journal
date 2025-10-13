import SwiftUI

struct FolderTemplatePickerView: View {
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
