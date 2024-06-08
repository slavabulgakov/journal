import CoreData

extension FoldersListViewModel {
    final class FolderListItem: ListItem {
        @Published var title: String
        let id: UUID
        let tap: () -> Void
        let delete: (() -> Void)?
        let edit: (() -> Void)?

        init(id: UUID, title: String, tap: @escaping () -> Void, delete: (() -> Void)?, edit: (() -> Void)?) {
            self.id = id
            self.title = title
            self.tap = tap
            self.delete = delete
            self.edit = edit
        }
    }
}
