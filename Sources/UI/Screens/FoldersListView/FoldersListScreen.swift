import SwiftUI

struct FoldersListScreen: View {
    var coordinator: FoldersListScreenCoordinator
    var contextProvider: ContextProvider
    @ObservedObject var syncMonitor: SyncMonitor

    var body: some View {
        FoldersListView(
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
                Button(
                    "Add",
                    systemImage: "plus",
                    action: {
                        coordinator.showSettings(for: nil) { [coordinator] folder in
                            coordinator.showNotes(for: folder)
                        }
                    })
            }
        })
        .navigationTitle("Folders" + (syncMonitor.isInProgress ? " (Syncing...)" : ""))
        .navigationBarTitleDisplayMode(.inline)
        .modifier(SearchNotesModifier(factory: SearchAllNotesFetchRequestFactory(), contextProvider: contextProvider, onTapNote: coordinator.show))
    }
}
