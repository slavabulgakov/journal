import SwiftUI

struct FoldersListView: View {
    var coordinator: FoldersListViewCoordinator
    var contextProvider: ContextProvider

    var body: some View {
        UnderlyingFoldersListView(
            swipeAction: .action(title: "Edit", systemImage: "pencil", action: { [coordinator] folder in
                coordinator.showSettings(for: folder, onFinish: { _ in })
            }),
            onTap: coordinator.showNotes,
            onTapAllNotes: coordinator.showAllNotes,
            onTapNotes: coordinator.showNotesFolder,
            contextProvider: contextProvider
        )
        .toolbar(content: {
            ToolbarItem(placement: .automatic) {
                Button("Add") {
                    coordinator.showSettings(for: nil) { [coordinator] folder in
                        coordinator.showNotes(for: folder)
                    }
                }
            }
        })
    }
}
