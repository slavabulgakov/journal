import Foundation

extension SearchViewModel {
    struct SearchListItem: Identifiable {
        let id: UUID
        let title: String
        let folderName: String?
        let foundFragment: AttributedString?
        let tap: () -> Void
    }
}
