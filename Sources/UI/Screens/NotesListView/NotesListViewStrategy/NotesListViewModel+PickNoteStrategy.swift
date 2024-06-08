import CoreData

extension NotesListViewModel {
    final class PickNoteStrategy: NotesListViewStrategy {
        let shouldCreateNewNote = false
        var fetchRequest: NSFetchRequest<Note> {
            Note.makeDefaultFetchRequest()
        }
        let folder: Folder? = nil
        private let coordinator: NotesListViewCoordinator

        init(coordinator: NotesListViewCoordinator) {
            self.coordinator = coordinator
        }

        func tap(_ note: Note) {
            coordinator.dismissAndReturn(note)
        }

        func onNewNoteAdded(_ note: Note) {}
    }
}
