import CoreData
import UIKit
import SwiftUI

@MainActor
final class ScreenFactory {
    let coreData: CoreData
    let serviceLocator: ServiceLocator
    private let externalContent: ExternalContent
    private var viewContext: NSManagedObjectContext { coreData.contextProvider.viewContext }

    init(_ serviceLocator: ServiceLocator, externalContent: ExternalContent) {
        self.serviceLocator = serviceLocator
        coreData = serviceLocator.get()
        self.externalContent = externalContent
    }

    func makeFoldersListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = FoldersListViewCoordinator(presenter, screenFactory: self)
            let viewModel = FoldersListViewModel(viewContext, coordinator: coordinator)
            let listView = ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
                .withAddToolbarButton(onTap: viewModel.add)
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: SearchAllNotesFetchRequestFactory())
        })
    }

    func makeOpenFolderNotesListView(_ folder: Folder) -> UIViewController {
        withPresenter(make: { presenter in
            let listView = makeOpenNotesListView(folder, presenter: presenter)
            let factory = SearchFolderNotesFetchRequestFactory(folder)
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: factory)
        })
    }

    func makeOpenAllNotesListView() -> UIViewController {
        withPresenter(make: { presenter in
            let factory = SearchAllNotesFetchRequestFactory()
            let listView = makeOpenNotesListView(nil, presenter: presenter)
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: factory)
        })
    }

    private func makeOpenNotesListView(_ folder: Folder?, presenter: Presenter) -> some View {
        let coordinator = NotesListViewCoordinator(presenter, screenFactory: self)
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = NotesListViewModel(
            coreData,
            coordinator: coordinator,
            strategy: strategy
        )
        presenter.title = notesViewModel.title
        return ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withAddToolbarButton(onTap: notesViewModel.add)
    }

    func makeTrashView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TrashViewCoordinator(presenter, screenFactory: self)
            let viewModel = TrashViewModel(coreData.contextProvider.viewContext, coordinator: coordinator)
            presenter.title = viewModel.title
            let listView = ListView<TrashViewModel, TrashListItemView>(viewModel: viewModel)
            let factory = SearchTrashNotesFetchRequestFactory()
            return makeHostingControllerWithSearchBar(listView, presenter: presenter, factory: factory)
        })
    }

    private func makeHostingControllerWithSearchBar(_ view: some View, presenter: Presenter, factory: some SearchNotesFetchRequestFactory) -> UIViewController {
        let vc = UIHostingController(rootView: view)
        vc.navigationItem.searchController = makeSearchController(presenter, factory: factory)
        vc.navigationItem.hidesSearchBarWhenScrolling = false
        return vc
    }

    private func makeSearchController(_ screenRootPresenter: Presenter, factory: some SearchNotesFetchRequestFactory) -> UISearchController {
        let coordinator = SearchViewCoordinator(screenRootPresenter, screenFactory: self)
        let searchTextSource = SearchTextSource()
        let searchViewModel = SearchViewModel(coreData, searchTextSource: searchTextSource, coordinator: coordinator, factory: factory)
        let searchController = UISearchController(searchResultsController: SearchViewController(searchViewModel))
        searchController.searchBar.placeholder = "Search notes"
        searchController.searchBar.delegate = searchTextSource
        searchController.searchBar.autocapitalizationType = .none
        searchController.searchResultsUpdater = searchTextSource
        return searchController
    }

    func makePickNotesView(selectNote: @escaping (Note) -> Void) -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = NotesListViewCoordinator(presenter, screenFactory: self, onFinish: selectNote)
            let strategy = NotesListViewModel.PickNoteStrategy(coordinator: coordinator)
            let notesViewModel = NotesListViewModel(
                coreData,
                coordinator: coordinator,
                strategy: strategy
            )
            presenter.title = notesViewModel.title
            return ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
                .withAddToolbarButton(onTap: notesViewModel.add)
        })
    }

    func makeEditNoteView(_ note: Note) -> UIViewController {
        withPresenter { presenter in
            let coordinator = NoteViewCoordinator(presenter, screenFactory: self)
            let strategy = NoteViewModel.OpenNoteStrategy(coreData, note: note, coordinator: coordinator, externalContent: externalContent)
            let noteViewModel = NoteViewModel(strategy)
            presenter.title = noteViewModel.title
            return NoteView(viewModel: noteViewModel)
        }
    }
    
    func makeAddNoteView(_ folder: Folder?, onAdded: @escaping (Note) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = NoteViewCoordinator(presenter, screenFactory: self, onFinish: onAdded)
            let strategy = NoteViewModel.AddNoteStrategy(viewContext, folder: folder, coordinator: coordinator, externalContent: externalContent)
            let noteViewModel = NoteViewModel(strategy)
            presenter.title = noteViewModel.title
            return NoteView(viewModel: noteViewModel)
        }
    }

    func makeDataExtractorView(actionLink: ActionLink, text: String, onFill: @escaping ([String: String]) -> Void) -> UIViewController {
        withPresenter { presenter in
            presenter.title = "DataExtractorView"
            let coordinator = BaseModalCoordinator<[String: String]>(presenter, screenFactory: self, onFinish: onFill)
            let viewModel = DataExtractorViewModel(actionLink: actionLink, coordinator: coordinator, text: text)
            return DataExtractorView(viewModel: viewModel)
        }
    }

    func makeFolderView(_ folder: Folder?, onEdited: @escaping (Folder) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = FolderViewCoordinator(presenter, screenFactory: self, onFinish: onEdited)
            let viewModel = FolderViewModel(
                coreData.contextProvider.viewContext,
                coordinator: coordinator, 
                folder: folder
            )
            presenter.title = viewModel.folderName
            return FolderView(viewModel: viewModel)
        }
    }

    func makeActionLinksView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinksListViewCoordinator(presenter, screenFactory: self)
            let viewModel = ActionLinksListViewModel(viewContext, coordinator: coordinator)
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

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = MainListViewCoordinator(presenter, screenFactory: self)
            let mainViewModel = MainListViewModel(coordinator: coordinator)
            presenter.title = mainViewModel.title
            return MainListView(viewModel: mainViewModel)
        })
    }
    
    func makeInitialViewController() -> UIViewController {
        let viewControllers = [makeMainView(), makeFoldersListView()]
        let nc = UINavigationController()
        nc.navigationBar.prefersLargeTitles = true
        nc.setViewControllers(viewControllers, animated: false)
        return nc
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
