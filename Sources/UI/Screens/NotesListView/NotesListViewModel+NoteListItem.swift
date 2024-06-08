import CoreData

extension NotesListViewModel {
    final class NoteListItem: ListItem {
        let title: String
        let id: UUID
        let tap: () -> Void
        let delete: (() -> Void)?
        let edit: (() -> Void)? = nil

        init(id: UUID, title: String, tap: @escaping () -> Void, delete: @escaping () -> Void) {
            self.title = title
            self.id = id
            self.tap = tap
            self.delete = delete
        }
    }
}
