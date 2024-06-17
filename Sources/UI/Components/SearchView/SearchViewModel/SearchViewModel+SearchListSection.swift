extension SearchViewModel {
    struct SearchListSection: Identifiable {
        let id: Int
        let title: String
        let items: [SearchListItem]
    }
}
