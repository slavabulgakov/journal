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
        withPresenter(make: { presenter in
            let viewModel = serviceLocator.make(factory: FoldersListViewModel.init, parameters: coordinator)
            let listView = ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
                .withAddToolbarButton(onTap: viewModel.add)
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
        })
    }

    func makeOpenFolderNotesListView(_ folder: Folder, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        withPresenter(make: { presenter in
            let listView = makeOpenNotesListView(folder, presenter: presenter, coordinator: coordinator)
            let factory = SearchFolderNotesFetchRequestFactory(folder)
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: factory, coordinator: coordinator)
        })
    }

    func makeOpenAllNotesListView(coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        withPresenter(make: { presenter in
            let factory = SearchAllNotesFetchRequestFactory()
            let listView = makeOpenNotesListView(nil, presenter: presenter, coordinator: coordinator)
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: factory, coordinator: coordinator)
        })
    }

    private func makeOpenNotesListView(_ folder: Folder?, presenter: Presenter, coordinator: NotesListViewCoordinatorProtocol) -> some View {
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        presenter.title = notesViewModel.title
        return ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withAddToolbarButton(onTap: notesViewModel.add)
    }

    func makeTrashView(coordinator: TrashViewCoordinator & SearchViewCoordinator) -> UIViewController {
        withPresenter(make: { presenter in
            let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: coordinator)
            presenter.title = viewModel.title
            let listView = ListView<TrashViewModel, TrashListItemView>(viewModel: viewModel)
            let factory = SearchTrashNotesFetchRequestFactory()
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: factory, coordinator: coordinator)
        })
    }

    private func makeHostingControllerWithSearchBar(_ view: some View, presenter: Presenter, factory: some SearchNotesFetchRequestFactory, coordinator: SearchViewCoordinator) -> UIViewController {
        let vc = UIHostingController(rootView: view, title: presenter.title)
        vc.navigationItem.searchController = makeSearchController(presenter, factory: factory, coordinator: coordinator)
        vc.navigationItem.hidesSearchBarWhenScrolling = false
        return vc
    }

    private func makeSearchController(_ screenRootPresenter: Presenter, factory: some SearchNotesFetchRequestFactory, coordinator: SearchViewCoordinator) -> UISearchController {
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
        withPresenter { presenter in
            let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, coordinator)
            let noteViewModel = NoteViewModel(strategy)
            presenter.title = noteViewModel.title
            return NoteView(viewModel: noteViewModel)
        }
    }
    
    func makeAddNoteView(_ folder: Folder?, coordinator: NoteViewCoordinator) -> UIViewController {
        withPresenter { presenter in
            let strategy = serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, coordinator)
            let noteViewModel = NoteViewModel(strategy)
            presenter.title = noteViewModel.title
            return NoteView(viewModel: noteViewModel)
        }
    }
    
    func makeFieldPickerView(data: Data, coordinator: FieldPickerViewCoordinator) -> UIViewController {
        withPresenter { presenter in
            presenter.title = "FieldPickerView"
            return FieldPickerView(data: data, coordinator: coordinator)
        }
    }

    func makeDataExtractorView(actionLink: ActionLink, text: String, coordinator: DataExtractorViewCoordinator) -> UIViewController {
        withPresenter { presenter in
            presenter.title = "DataExtractorView"
            let viewModel = DataExtractorViewModel(actionLink: actionLink, coordinator: coordinator, text: text)
            return DataExtractorView(viewModel: viewModel)
        }
    }

    func makeFolderView(_ folder: Folder?, onEdited: @escaping (Folder) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = FolderViewCoordinator(presenter, screenFactory: self, onFinish: onEdited)
            let viewModel = serviceLocator.make(factory: FolderViewModel.init, parameters: coordinator, folder)
            presenter.title = viewModel.folderName
            return FolderView(viewModel: viewModel)
        }
    }

    func makeActionLinksView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinksListViewCoordinator(presenter, screenFactory: self)
            let viewModel = serviceLocator.make(factory: ActionLinksListViewModel.init, parameters: coordinator)
            presenter.title = viewModel.title
            return ListView<ActionLinksListViewModel, ActionLinkListItemView>(viewModel: viewModel)
                .withAddToolbarButton(onTap: viewModel.add)
        }
    }

    func makeActionLinkView(_ actionLink: ActionLink?, isEditMode: Bool, onAdded: @escaping (ActionLink) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinkViewCoordinator(presenter, screenFactory: self, onFinish: onAdded)
            let viewModel = serviceLocator.make(factory: ActionLinkViewModel.init, parameters: actionLink, coordinator)
            presenter.title = viewModel.title
            return ActionLinkView(viewModel: viewModel, isEditMode: isEditMode)
        }
    }

    func makeSchemeView(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = BaseModalCoordinator(presenter, screenFactory: self, onFinish: onFinish)
            let schemeViewModel = SchemeViewModel(scheme, schemes: schemes, coordinator: coordinator)
            presenter.title = schemeViewModel.name
            return SchemeView(viewModel: schemeViewModel)
        }
    }

    func makeMainListView(coordinator: MainListViewCoordinator) -> UIViewController {
        let mainListViewModel = MainListViewModel(coordinator: coordinator)
        return UIHostingController(rootView: MainListView(viewModel: mainListViewModel), title: mainListViewModel.title)
    }
    
    func makeQuickLookPreviewController(url: URL) -> UIViewController {
        QuickLookPreviewController(url: url)
    }

    func makeRegexView(regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = BaseModalCoordinator(presenter, screenFactory: self, onFinish: onChanged)
            let viewModel = RegexViewModel(regex: regex, regexes: regexes, coordinator: coordinator)
            presenter.title = "Regex"
            return RegexView(viewModel: viewModel)
        }
    }

    func makeTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) -> UIViewController {
        withPresenter { presenter in
            presenter.title = "Transformations"
            let coordinator = TransformationsViewCoordinator(presenter, screenFactory: self)
            let viewModel = TransformationsViewModel(
                coordinator: coordinator,
                variablesTransformations: variablesTransformations,
                onVariablesTransformationsChange: onVariablesTransformationsChange
            )
            return TransformationsView(viewModel: viewModel)
        }
    }

    func makeTransformationView(
        transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation],
        onFinish: @escaping ([ActionLink.Transformation]) -> Void
    ) -> UIViewController {
        withPresenter { presenter in
            presenter.title = "Transformations"
            let coordinator = BaseModalCoordinator<[ActionLink.Transformation]>(presenter, screenFactory: self, onFinish: onFinish)
            let viewModel = TransformationViewModel(transformation, transformations: transformations, coordinator: coordinator)
            return TransformationView(viewModel: viewModel)
        }
    }
}
