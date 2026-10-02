import SwiftUI
import CoreData

struct FoldersListScreen: View {
    #if DEBUG
    private let maxFreeFoldersCount = 2
    #else
    private let maxFreeFoldersCount = 5
    #endif

    var coordinator: FoldersListScreenCoordinator
    var contextProvider: ContextProvider
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Folder>
    var analytics: AnalyticsManagerProtocol
    @ObservedObject var premiumSubscriptionManager: PremiumSubscriptionManager
    @State private var displayHelp = false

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
        .toolbar(content: {
            if !premiumSubscriptionManager.hasPremiumSubscription {
                ToolbarItem(id: PremiumSubscriptionToolbarButton.toolbarItemID, placement: .topBarTrailing) {
                    PremiumSubscriptionToolbarButton()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                HelpButton(displayHelp: $displayHelp)
            }
            ToolbarItem(placement: .topBarTrailing) {
                makeAddButton()
            }
        })
        // If count exists, add 3 to account for the three default folders: "All notes", "Notes", "Trash"
        .navigationTitle("Folders", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count.map({ $0 + 3 }))
        .notesSearchable(config: SearchAllNotesConfig(), contextProvider: contextProvider, onNoteTap: coordinator.show)
        .onAppear { analytics.track(FolderTracking.Screen.foldersList) }
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
        .environment(\.helpTag, .folders)
    }

    private func makeAddButton() -> some View {
        Button("Add", systemImage: "plus", action: {
            let foldersCount: Int
            do throws(JournalError) {
                foldersCount = try entityCountMonitor.count.unwrap()
            } catch {
                log(error)
                foldersCount = 0
            }
            guard !premiumSubscriptionManager.hasPremiumSubscription && foldersCount >= maxFreeFoldersCount else {
                addNewFolder()
                return
            }
            coordinator.showPremiumLimitWarning(maxFoldersCount: maxFreeFoldersCount, currentFoldersCount: foldersCount) { success in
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
