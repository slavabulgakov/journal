extension SearchViewModel {
    final class SearchListItem: ListItem {
        let title: String
        let folderName: String?
        let foundFragment: String?
        let tap: () -> Void
        let delete: (() -> Void)? = nil
        let edit: (() -> Void)? = nil

        init(title: String, folderName: String?, foundFragment: String?, tap: @escaping () -> Void) {
            self.title = title
            self.folderName = folderName
            self.foundFragment = foundFragment
            self.tap = tap
        }
    }
}
