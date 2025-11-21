import UIKit

final class SearchTextSource: NSObject, ObservableObject, UISearchBarDelegate, UISearchResultsUpdating {
    var onChange: ((String) -> Void)?
    var searchText = "" {
        didSet {
            onChange?(searchText)
        }
    }

    func updateSearchResults(for searchController: UISearchController) {
        searchText = searchController.searchBar.text ?? ""
    }
}
