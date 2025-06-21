import CoreData
import UIKit
import SwiftUI

@MainActor
final class ScreenFactory {
    let serviceLocator: ServiceLocator

    init(_ serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
    }

    func makeOpenFolderNotesListView(_ folder: Folder, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        let factory = SearchFolderNotesFetchRequestFactory(folder)
        return makeOpenNotesListView(folder, coordinator: coordinator, factory: factory)
    }

    func makeOpenAllNotesListView(coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        let factory = SearchAllNotesFetchRequestFactory()
        return makeOpenNotesListView(nil, coordinator: coordinator, factory: factory)
    }

    func makeHostingControllerWithSearchBar(_ view: some View, title: String, factory: some SearchNotesFetchRequestFactory, coordinator: SearchViewCoordinator) -> UIViewController {
        let vc = UIHostingController(rootView: view, title: title)
        vc.navigationItem.searchController = makeSearchController(factory: factory, coordinator: coordinator)
        vc.navigationItem.hidesSearchBarWhenScrolling = false
        return vc
    }

    private func makeSearchController(factory: some SearchNotesFetchRequestFactory, coordinator: SearchViewCoordinator) -> UISearchController {
        let searchTextSource = SearchTextSource()
        let searchViewModel = serviceLocator.make(factory: SearchViewModel.init, parameters: searchTextSource, coordinator, factory)
        let searchController = UISearchController(searchResultsController: SearchViewController(searchViewModel))
        searchController.searchBar.placeholder = "Search notes"
        searchController.searchBar.delegate = searchTextSource
        searchController.searchBar.autocapitalizationType = .none
        searchController.searchResultsUpdater = searchTextSource
        return searchController
    }

    func makeActionLinkView(_ actionLink: ActionLink?, mode: ActionLinkViewModel.Mode, coordinator: ActionLinkViewCoordinatorProtocol) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinkViewModel.init, parameters: actionLink, coordinator, mode)
        let view = ActionLinkView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: viewModel.title)
    }
}
