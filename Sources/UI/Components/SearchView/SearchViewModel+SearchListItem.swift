import Foundation

extension SearchViewModel {
    struct SearchListSection: Identifiable {
        let id: Int
        let title: String
        let items: [SearchListItem]
    }
    
    struct SearchListItem: Identifiable {
        let id: UUID
        let title: String
        let folderName: String?
        let foundFragment: AttributedString?
        let tap: () -> Void
        let delete: (() -> Void)? = nil
        let edit: (() -> Void)? = nil
    }
}
