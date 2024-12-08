import CoreData

extension NotesListViewModel {
    final class OpenNoteStrategy: NotesListViewStrategy {
        var fetchRequest: NSFetchRequest<Note> {
            if let folder {
                Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
            } else {
                Note.makeDefaultFetchRequest()
            }
        }
        let folder: Folder?
        private let coordinator: NotesListViewCoordinator

        init(_ coordinator: NotesListViewCoordinator, folder: Folder?) {
            self.coordinator = coordinator
            self.folder = folder
        }

        func tap(_ note: Note) {
            coordinator.show(note)
        }

        func onNewNoteAdded(_ note: Note) {
            coordinator.show(note)
        }
    }
}
