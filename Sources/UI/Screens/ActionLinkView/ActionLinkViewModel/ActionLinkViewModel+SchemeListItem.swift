import Foundation

extension ActionLinkViewModel {
    final class SchemeListItem: Identifiable {
        let title: String
        let id: UUID
        let tap: () -> Void
        let delete: () -> Void

        init(id: UUID, title: String, tap: @escaping () -> Void, delete: @escaping () -> Void) {
            self.title = title
            self.id = id
            self.tap = tap
            self.delete = delete
        }
    }
}
