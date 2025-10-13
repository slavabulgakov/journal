import SwiftUI

struct NotesListView: View {
    @State private var error: Error? = nil
    var content: UnderlyingNotesListViewModel.Content
    var coordinator: NotesListViewCoordinatorProtocol
    var entityListenersManager: EntityListenersManager
    var contextProvider: ContextProvider

    var body: some View {
        UnderlyingNotesListView(
            content: content,
            swipeAction: .action(title: "move", systemImage: "folder") { note in
                move(note)
            },
            onTap: coordinator.show,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider
        )
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Add", action: {
                    coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
                })
            }
        })
        .errorAlert(error: $error)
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
            let viewContext = contextProvider.viewContext
            do throws(JournalError) {
                try viewContext.journal.saveIfNeeded()
            } catch {
                viewContext.rollback()
                self.error = error
            }
        }
    }
}
