import Foundation

extension ActionLinkViewModel {
    struct RegexListItem: Identifiable, Hashable {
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

        static func == (lhs: ActionLinkViewModel.RegexListItem, rhs: ActionLinkViewModel.RegexListItem) -> Bool {
            lhs.id == rhs.id && lhs.regex == rhs.regex
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
            hasher.combine(regex)
        }
    }
}
