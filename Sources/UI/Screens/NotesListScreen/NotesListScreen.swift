import SwiftUI
import CoreData

struct NotesListScreen<Config: SearchNotesConfig>: View {
    @State private var error: Error?
    @State private var isSearchPresented: Bool = false
    var content: NotesListViewModel.Content
    var coordinator: NotesListScreenCoordinator
    var config: Config
    var entityListenersManager: EntityListenersManager
    var contextProvider: ContextProvider
    var syncMonitor: SyncMonitor
    var persistentContainer: NSPersistentContainer
    var analytics: AnalyticsManagerProtocol
    @ObservedObject var premiumSubscriptionManager: PremiumSubscriptionManager
    @State private var displayHelp = false

    var body: some View {
        NotesListView(
            content: content,
            swipeAction: .action(title: "move", tintColor: .indigo, systemImage: "folder") { note in
                move(note)
            },
            onTap: coordinator.show,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider,
            syncMonitor: syncMonitor,
            persistentContainer: persistentContainer,
            analytics: analytics
        )
        .toolbar(content: {
            if !premiumSubscriptionManager.hasPremiumSubscription {
                ToolbarItem(id: PremiumSubscriptionToolbarButton.toolbarItemID, placement: .topBarTrailing) {
                    PremiumSubscriptionToolbarButton()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                makeImportMenu()
            }
            if let folder = content.folder {
                ToolbarItem(placement: .navigationBarTrailing) {
                    makeAddButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        makeEditButton(folder)
                        HelpButton(displayHelp: $displayHelp)
                    }
                }
            } else {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HelpButton(displayHelp: $displayHelp)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    makeAddButton()
                }
            }
        })
        .errorAlert(error: $error)
        .notesSearchable(config: config, contextProvider: contextProvider, isPresented: $isSearchPresented, onNoteTap: coordinator.show)
        .onReceive(NotificationCenter.default.publisher(for: .searchActivated), perform: { _ in
            isSearchPresented = true
        })
        .onAppear { analytics.track(NoteTracking.Screen.notesList) }
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
        .environment(\.helpTag, .notes)
    }

    private func makeAddButton() -> some View {
        Button("Add", systemImage: "plus", action: {
            let activeNotesCount: Int
            do throws(JournalError) {
                activeNotesCount = try contextProvider.viewContext.journal.count(for: Note.makeDefaultFetchRequest())
            } catch {
                self.error = error
                log(error)
                return
            }
            guard !premiumSubscriptionManager.hasPremiumSubscription && activeNotesCount >= Constants.maxFreeNotesCount else {
                coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
                return
            }
            coordinator.showPremiumLimitWarning(
                maxNotesCount: Constants.maxFreeNotesCount,
                activeNotesCount: activeNotesCount,
                onFinish: { success in
                    if success {
                        coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
                    }
                }
            )
        })
    }

    private func makeImportMenu() -> some View {
        Menu {
            Section {
                Button("Files", action: { coordinator.showImportContentView(PrefilledExternalContent([.fileURL: []]), in: content.folder) })
                Button("Field", action: { coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(URL(fileURLWithPath: ""))]), in: content.folder) })
                Button("Photos", action: { /* no-op, kept in settings for now */ })
                Button("From text", action: { coordinator.showImportContentView(EmptyExternalContent(), in: content.folder) })
            } header: {
                Text("Import...")
            }
        } label: {
            Label("Import", systemImage: "square.and.arrow.down")
        }
    }

    private func makeEditButton(_ folder: EntityID<Folder>) -> some View {
        Button("Edit", systemImage: "pencil", action: {
            coordinator.showSettings(for: folder, onFinish: { _ in })
        })
    }

    private func move(_ note: Note) {
        coordinator.showFolderPicker { pickedFolder in
            let folder: Folder? = switch pickedFolder {
            case .folder(let folder):
                folder
            case .notesFolder:
                nil
            }
            note.changeFolder(to: folder)
            analytics.track(NoteTracking.Event.moved)
            save()
        }
    }

    private func save() {
        do throws(JournalError) {
            try contextProvider.viewContext.journal.saveOrRollback()
        } catch {
            self.error = error
        }
    }
}
