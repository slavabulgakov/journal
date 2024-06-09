import SwiftUI
import CoreData

final class SearchController: UIHostingController<ListView<SearchViewModel>>, UISearchBarDelegate, UISearchResultsUpdating {
    private let searchViewModel: SearchViewModel
    init(_ context: NSManagedObjectContext) {
        searchViewModel = SearchViewModel(context)
        super.init(rootView: ListView(viewModel: searchViewModel))
    }

    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateSearchResults(for searchController: UISearchController) {
        searchViewModel.fetch(searchController.searchBar.text ?? "")
    }
}
