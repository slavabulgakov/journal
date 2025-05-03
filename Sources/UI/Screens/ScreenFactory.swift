import CoreData
import UIKit
import SwiftUI

@MainActor
final class ScreenFactory {
    let serviceLocator: ServiceLocator

    init(_ serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
    }

    func makeFoldersListView(coordinator: FoldersListViewCoordinator & SearchViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: FoldersListViewModel.init, parameters: coordinator)
        let listView = ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
            .withAddToolbarButton(onTap: viewModel.add)
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
    }

    func makeOpenFolderNotesListView(_ folder: Folder, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        let factory = SearchFolderNotesFetchRequestFactory(folder)
        return makeOpenNotesListView(folder, coordinator: coordinator, factory: factory)
    }

    func makeOpenAllNotesListView(coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        let factory = SearchAllNotesFetchRequestFactory()
        return makeOpenNotesListView(nil, coordinator: coordinator, factory: factory)
    }

    private func makeOpenNotesListView(_ folder: Folder?, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator, factory: some SearchNotesFetchRequestFactory) -> UIViewController {
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let listView = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withAddToolbarButton(onTap: notesViewModel.add)
        return makeHostingControllerWithSearchBar(listView, title: notesViewModel.title, factory: factory, coordinator: coordinator)
    }

    func makeTrashView(coordinator: TrashViewCoordinator & SearchViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: coordinator)
        let listView = ListView<TrashViewModel, TrashListItemView>(viewModel: viewModel)
        let factory = SearchTrashNotesFetchRequestFactory()
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: factory, coordinator: coordinator)
    }

    private func makeHostingControllerWithSearchBar(_ view: some View, title: String, factory: some SearchNotesFetchRequestFactory, coordinator: SearchViewCoordinator) -> UIViewController {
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

    func makePickNotesView(coordinator: NotesListViewCoordinator) -> UIViewController {
        let strategy = NotesListViewModel.PickNoteStrategy(coordinator: coordinator)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let view = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add", action: notesViewModel.add)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", action: notesViewModel.cancel)
                }
            })
        return UIHostingController(rootView: view, title: notesViewModel.title)
    }

    func makeEditNoteView(_ note: Note, coordinator: NoteViewCoordinatorProtocol) -> UIViewController {
        let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, coordinator)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        return UIHostingController(rootView: view, title: noteViewModel.title)
    }
    
    func makeAddNoteView(_ folder: Folder?, coordinator: NoteViewCoordinator) -> UIViewController {
        let strategy = serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, coordinator)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        return UIHostingController(rootView: view, title: noteViewModel.title)
    }
    
    func makeFieldPickerView(data: Data, coordinator: FieldPickerViewCoordinator) -> UIViewController {
        let view = FieldPickerView(data: data, coordinator: coordinator)
        return UIHostingController(rootView: view, title: "FieldPickerView")
    }

    func makeDataExtractorView(actionLink: ActionLink, text: String, coordinator: DataExtractorViewCoordinator) -> UIViewController {
        let viewModel = DataExtractorViewModel(actionLink: actionLink, coordinator: coordinator, text: text)
        let view = DataExtractorView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "DataExtractorView")
    }

    func makeFolderView(_ folder: Folder?, coordinator: FolderViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: FolderViewModel.init, parameters: coordinator, folder)
        let view = FolderView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: viewModel.folderName)
    }

    func makeActionLinksView(coordinator: ActionLinksListViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinksListViewModel.init, parameters: coordinator)
        let view = ListView<ActionLinksListViewModel, ActionLinkListItemView>(viewModel: viewModel)
            .withAddToolbarButton(onTap: viewModel.add)
        return UIHostingController(rootView: view, title: viewModel.title)
    }

    func makeActionLinkView(_ actionLink: ActionLink?, isEditMode: Bool, coordinator: ActionLinkViewCoordinatorProtocol) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinkViewModel.init, parameters: actionLink, coordinator)
        let view = ActionLinkView(viewModel: viewModel, isEditMode: isEditMode)
        return UIHostingController(rootView: view, title: viewModel.title)
    }

    func makeSchemeView(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], coordinator: BaseModalCoordinator<[ActionLink.Scheme]>) -> UIViewController {
        let schemeViewModel = SchemeViewModel(scheme, schemes: schemes, coordinator: coordinator)
        let view = SchemeView(viewModel: schemeViewModel)
        return UIHostingController(rootView: view, title: schemeViewModel.name)
    }

    func makeMainListView(coordinator: MainListViewCoordinator) -> UIViewController {
        let mainListViewModel = MainListViewModel(coordinator: coordinator)
        return UIHostingController(rootView: MainListView(viewModel: mainListViewModel), title: mainListViewModel.title)
    }
    
    func makeQuickLookPreviewController(url: URL) -> UIViewController {
        QuickLookPreviewController(url: url)
    }

    func makeRegexView(regex: String?, regexes: [String], coordinator: RegexViewCoordinator) -> UIViewController {
        let viewModel = RegexViewModel(regex: regex, regexes: regexes, coordinator: coordinator)
        let view = RegexView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Regex")
    }

    func makeTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        coordinator: TransformationsViewCoordinator,
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) -> UIViewController {
        let viewModel = TransformationsViewModel(
            coordinator: coordinator,
            variablesTransformations: variablesTransformations,
            onVariablesTransformationsChange: onVariablesTransformationsChange
        )
        let view = TransformationsView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Transformations")
    }

    func makeTransformationView(
        transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation],
        coordinator: TransformationViewCoordinator
    ) -> UIViewController {
        let viewModel = TransformationViewModel(transformation, transformations: transformations, coordinator: coordinator)
        let view = TransformationView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Transformations")
    }
}
