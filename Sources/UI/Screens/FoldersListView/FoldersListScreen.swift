import SwiftUI
import CoreData

struct FoldersListScreen: View {
    var coordinator: FoldersListScreenCoordinator
    var contextProvider: ContextProvider
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Folder>
    @State private var isSearchPresented: Bool = false

    init(coordinator: FoldersListScreenCoordinator, contextProvider: ContextProvider, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.coordinator = coordinator
        self.contextProvider = contextProvider
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor<Folder>(makeFetchRequest: FoldersListView.makeFetchRequestFactory(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

    var body: some View {
        FoldersListView(
            swipeAction: .action(title: "Edit", systemImage: "pencil", action: { [coordinator] folder in
                coordinator.showSettings(for: EntityID(folder), onFinish: { _ in })
            }),
            footers: [
                .init(id: "trash", title: "Trash", systemImage: "trash", onTap: {
                    coordinator.showTrash()
                })
            ],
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
        // If count exists, add 3 to account for the three default folders: "All notes", "Notes", "Trash"
        .navigationTitle("Folders", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count.map({ $0 + 3 }))
        .notesSearchable(config: SearchAllNotesConfig(), contextProvider: contextProvider, isPresented: $isSearchPresented, onNoteTap: coordinator.show)
        .onReceive(NotificationCenter.default.publisher(for: .searchActivated), perform: { _ in
            isSearchPresented = true
        })
    }
}
