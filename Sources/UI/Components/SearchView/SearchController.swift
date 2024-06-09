import SwiftUI
import CoreData

final class SearchController: UIHostingController<SearchView>, UISearchBarDelegate, UISearchResultsUpdating {
    private let searchViewModel: SearchViewModel
    init(_ context: NSManagedObjectContext, coordinator: SearchViewCoordinator) {
        searchViewModel = SearchViewModel(context, coordinator: coordinator)
        super.init(rootView: SearchView(viewModel: searchViewModel))
    }

    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateSearchResults(for searchController: UISearchController) {
        searchViewModel.fetch(searchController.searchBar.text ?? "")
    }
}
