import UIKit
import Combine

final class SearchTextSource: NSObject, ObservableObject, UISearchBarDelegate, UISearchResultsUpdating {
    let searchTextPublisher = CurrentValueSubject<String?, Never>(nil)
    var searchText: String? {
        get { searchTextPublisher.value }
        set { searchTextPublisher.value = newValue }
    }

    func updateSearchResults(for searchController: UISearchController) {
        searchTextPublisher.value = searchController.searchBar.text
    }
}
