import CoreData

extension NotesListViewModel {
    final class PickNoteStrategy: NotesListViewStrategy {
        let shouldCreateNewNote = false
        var fetchRequest: NSFetchRequest<Note> {
            Note.makeDefaultFetchRequest()
        }
        let folder: Folder? = nil
        private let selectNote: (Note) -> Void

        init(selectNote: @escaping (Note) -> Void) {
            self.selectNote = selectNote
        }

        func tap(_ note: Note) {
            selectNote(note)
        }

        func onNewNoteAdded(_ note: Note) {}
    }
}
