import Foundation

extension ActionLinkViewModel {
    struct RegexListItem: Identifiable {
        var regex: String
        let id: UUID
        let tap: () -> Void
        let delete: () -> Void

        init(id: UUID, regex: String, tap: @escaping () -> Void, delete: @escaping () -> Void) {
            self.regex = regex
            self.id = id
            self.tap = tap
            self.delete = delete
        }
    }
}
