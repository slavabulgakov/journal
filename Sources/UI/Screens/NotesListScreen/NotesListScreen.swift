import SwiftUI
import CoreData

struct NotesListScreen<Factory: SearchNotesFetchRequestFactory>: View {
    @State private var error: Error?
    var content: NotesListViewModel.Content
    var coordinator: NotesListScreenCoordinator
    var factory: Factory
    var entityListenersManager: EntityListenersManager
    var contextProvider: ContextProvider
    var syncMonitor: SyncMonitor
    var persistentContainer: NSPersistentContainer

    var body: some View {
        NotesListView(
            content: content,
            swipeAction: .action(title: "move", systemImage: "folder") { note in
                move(note)
            },
            onTap: coordinator.show,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider,
            syncMonitor: syncMonitor,
            persistentContainer: persistentContainer
        )
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if let folder = content.folder {
                    Menu("More", systemImage: "ellipsis") {
                        makeAddButton()
                        makeEditButton(folder)
                    }
                } else {
                    makeAddButton()
                }
            }
        })
        .errorAlert(error: $error)
        .modifier(SearchNotesModifier(factory: factory, contextProvider: contextProvider, onTapNote: coordinator.show))
    }

    private func makeAddButton() -> some View {
        Button("Add", systemImage: "plus", action: {
            coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
        })
    }

    private func makeEditButton(_ folder: Folder) -> some View {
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
