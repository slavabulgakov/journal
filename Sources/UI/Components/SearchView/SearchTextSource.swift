import UIKit

final class SearchTextSource: NSObject, ObservableObject, UISearchBarDelegate, UISearchResultsUpdating {
    @Published var searchText: String?

    func updateSearchResults(for searchController: UISearchController) {
        searchText = searchController.searchBar.text
    }
}
