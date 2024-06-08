import CoreData

extension SchemesListViewModel {
    final class SchemeListItem: ListItem {
        let title: String
        let id: UUID
        let tap: () -> Void
        let delete: (() -> Void)? = nil
        let edit: (() -> Void)? = nil

        init(id: UUID, title: String, tap: @escaping () -> Void) {
            self.id = id
            self.title = title
            self.tap = tap
        }
    }
}
