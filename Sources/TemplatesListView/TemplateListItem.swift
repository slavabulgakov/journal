import Foundation

extension TemplatesListViewModel {
    final class TemplateListItem: ListItem {
        let systemImage: String? = nil
        let tap: () -> Void
        let delete: (() -> Void)? = nil
        let edit: (() -> Void)?
        let title: String
        let id: UUID

        init(id: UUID, title: String, tap: @escaping () -> Void, edit: @escaping () -> Void) {
            self.id = id
            self.title = title
            self.tap = tap
            self.edit = edit
        }
    }
}
