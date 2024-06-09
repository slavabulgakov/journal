extension SearchViewModel {
    final class SearchListItem: ListItem {
        let title: String
        let tap: () -> Void
        let delete: (() -> Void)? = nil
        let edit: (() -> Void)? = nil

        init(title: String, tap: @escaping () -> Void) {
            self.title = title
            self.tap = tap
        }
    }
}
