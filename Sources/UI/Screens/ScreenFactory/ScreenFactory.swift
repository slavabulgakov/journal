import CoreData
import UIKit
import SwiftUI

@MainActor
struct ScreenFactory {
    var serviceLocator: ServiceLocator

    init(_ serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
    }

    func makeImportContentNotesListView(_ content: UnderlyingNotesListViewModel.Content, coordinator: ImportContentNotePickerCoordinator) -> UIViewController {
        let view = serviceLocator.make(factory: ImportContentNotePicker.NotesListView.init, parameters: content, coordinator)
        let factory = makeSearchNotesFetchRequestFactory(by: content)
        return makeHostingControllerWithSearchBar(view, title: content.description, factory: factory, coordinator: coordinator)
    }

    func makeFoldersListScreen(coordinator: FoldersListScreenCoordinator & SearchViewCoordinator) -> UIViewController {
        let listView = serviceLocator.make(factory: FoldersListScreen.init, parameters: coordinator)
        return makeHostingControllerWithSearchBar(listView, title: "Folders", factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
    }

    func makeImportContentNotePickerFoldersListView(coordinator: ImportContentNotePickerCoordinator & SearchViewCoordinator) -> UIViewController {
        let listView = serviceLocator.make(factory: ImportContentNotePicker.FoldersListView.init, parameters: coordinator)
        return makeHostingControllerWithSearchBar(listView, title: "Folders", factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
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

    func makeSearchNotesFetchRequestFactory(by content: UnderlyingNotesListViewModel.Content) -> SearchNotesFetchRequestFactory {
        switch content {
        case .folder(let folder):
            SearchFolderNotesFetchRequestFactory(folder)
        case .allNotes:
            SearchAllNotesFetchRequestFactory()
        case .notes:
            SearchNotesFolderFetchRequestFactory()
        }
    }

    func makeActionLinkView(mode: ActionLinkViewModel.Mode, coordinator: ActionLinkViewCoordinatorProtocol) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinkViewModel.init, parameters: mode, coordinator)
        let view = ActionLinkView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: viewModel.title)
    }

    func makeImportFieldsView(coodinator: ImportFieldsViewCoordinatorProtocol) -> UINavigationController {
        let viewModel = serviceLocator.make(factory: ImportFieldsViewModel.init, parameters: coodinator)
        let vc = UIHostingController(rootView: ImportFieldsView(viewModel: viewModel), title: "Journal")
        let nc = UINavigationController(rootViewController: vc)
        nc.navigationBar.prefersLargeTitles = true
        return nc
    }

    func makeImportFieldsWebView(_ url: Binding<URL?>, state: Published<ImportFieldsWebViewState?>, coordinator: ImportFieldsViewCoordinatorProtocol) -> UIViewController {
        let view = ImportFieldsWebView(url, state: state, coordinator: coordinator)
        let vc = UIHostingController(rootView: view)
        return UINavigationController(rootViewController: vc)
    }
}
