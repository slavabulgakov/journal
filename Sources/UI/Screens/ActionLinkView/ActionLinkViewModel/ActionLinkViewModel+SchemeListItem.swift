import Foundation

extension CustomFieldDefinitionViewModel {
    struct SchemeListItem: Identifiable {
        let title: String
        let id: String
        let tap: () -> Void
        let delete: () -> Void

        init(id: String, title: String, tap: @escaping () -> Void, delete: @escaping () -> Void) {
            self.title = title
            self.id = id
            self.tap = tap
            self.delete = delete
        }
    }
}
