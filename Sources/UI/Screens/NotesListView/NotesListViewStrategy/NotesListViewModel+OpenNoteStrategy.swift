import CoreData

extension NotesListViewModel {
    final class OpenNoteStrategy: NotesListViewStrategy {
        let shouldCreateNewNote: Bool
        var fetchRequest: NSFetchRequest<Note> {
            if let folder {
                Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
            } else {
                Note.makeDefaultFetchRequest()
            }
        }
        let folder: Folder?
        private let coordinator: NotesListViewCoordinator

        init(_ coordinator: NotesListViewCoordinator, folder: Folder?, shouldCreateNewNote: Bool) {
            self.coordinator = coordinator
            self.folder = folder
            self.shouldCreateNewNote = shouldCreateNewNote
        }

        func tap(_ note: Note) {
            coordinator.show(note)
        }

        func onNewNoteAdded(_ note: Note) {
            coordinator.show(note)
        }
    }
}
