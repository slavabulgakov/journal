import SwiftUI
import CoreData

struct FoldersListScreen: View {
    #if DEBUG
    private let maxFreeFoldersCount = 2
    #else
    private let maxFreeFoldersCount = 5
    #endif

    // Default folders: "All notes", "Notes", "Trash"
    private let defaultFoldersCount = 3

    @State private var error: Error?
    var coordinator: FoldersListScreenCoordinator
    var contextProvider: ContextProvider
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Folder>
    var analytics: AnalyticsManagerProtocol
    @ObservedObject var premiumSubscriptionManager: PremiumSubscriptionManager
    private var foldersCount: Int? {
        entityCountMonitor.count.map({ $0 + defaultFoldersCount })
    }

    init(
        coordinator: FoldersListScreenCoordinator,
        contextProvider: ContextProvider,
        syncMonitor: SyncMonitor,
        persistentContainer: NSPersistentContainer,
        analytics: AnalyticsManagerProtocol,
        premiumSubscriptionManager: PremiumSubscriptionManager
    ) {
        self.coordinator = coordinator
        self.contextProvider = contextProvider
        self.syncMonitor = syncMonitor
        self.analytics = analytics
        self.premiumSubscriptionManager = premiumSubscriptionManager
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
        .errorAlert(error: $error)
        .toolbar(content: {
            ToolbarItem(placement: .automatic) {
                makeAddButton()
            }
        })
        .navigationTitle("Folders", isSyncing: syncMonitor.isInProgress, count: foldersCount)
        .notesSearchable(config: SearchAllNotesConfig(), contextProvider: contextProvider, onNoteTap: coordinator.show)
        .onAppear { analytics.track(FolderTracking.Screen.foldersList) }
    }

    private func makeAddButton() -> some View {
        Button("Add", systemImage: "plus", action: {
            let foldersCount: Int
            let maxAllFreeFoldersCount = maxFreeFoldersCount + defaultFoldersCount
            do throws(JournalError) {
                foldersCount = try self.foldersCount.unwrap()
            } catch {
                self.error = error
                log(error)
                return
            }
            guard !premiumSubscriptionManager.hasPremiumSubscription && foldersCount >= maxAllFreeFoldersCount else {
                addNewFolder()
                return
            }
            coordinator.showPremiumLimitWarning(maxFoldersCount: maxAllFreeFoldersCount, currentFoldersCount: foldersCount) { success in
                if success {
                    addNewFolder()
                }
            }
        })
    }

    private func addNewFolder() {
        coordinator.showSettings(for: nil) { [coordinator] folder in
            coordinator.showNotes(for: folder)
        }
    }
}
