import CoreData
import UIKit
import SwiftUI

@MainActor
final class ScreenFactory {
    private let coreData: CoreData
    private let externalContent: ExternalContent
    private var context: NSManagedObjectContext { coreData.viewContext }

    init(_ coreData: CoreData, externalContent: ExternalContent) {
        self.coreData = coreData
        self.externalContent = externalContent
    }

    func makeFoldersListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = FoldersListViewCoordinator(presenter, screenFactory: self)
            let viewModel = FoldersListViewModel(context, coordinator: coordinator)
            let vc = UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
            vc.navigationItem.searchController = makeSearchController(presenter, folder: nil)
            vc.navigationItem.hidesSearchBarWhenScrolling = false
            return vc
        })
    }

    func makeOpenNotesListView(_ folder: Folder?, shouldCreateNewNote: Bool) -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = NotesListViewCoordinator(presenter, screenFactory: self)
            let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder, shouldCreateNewNote: shouldCreateNewNote)
            let notesViewModel = NotesListViewModel(
                coreData,
                coordinator: coordinator,
                strategy: strategy
            )
            presenter.title = notesViewModel.title
            let vc = UIHostingController(rootView: ListView(viewModel: notesViewModel))
            vc.navigationItem.searchController = makeSearchController(presenter, folder: folder)
            vc.navigationItem.hidesSearchBarWhenScrolling = false
            return vc
        })
    }

    func makeSearchController(_ screenRootPresenter: Presenter, folder: Folder?) -> UISearchController {
        let coordinator = SearchViewCoordinator(screenRootPresenter, screenFactory: self)
        let searchTextSource = SearchTextSource()
        let searchViewModel = SearchViewModel(context, coordinator: coordinator, searchTextSource: searchTextSource, folder: folder)
        let searchController = UIHostingController(rootView: SearchView(viewModel: searchViewModel))
        let vc = UISearchController(searchResultsController: searchController)
        searchController.definesPresentationContext = true
        vc.searchBar.placeholder = "Search notes"
        vc.searchBar.delegate = searchTextSource
        vc.searchResultsUpdater = searchTextSource
        return vc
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
            return ListView(viewModel: notesViewModel)
        })
    }

    func makeTrashView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TrashViewCoordinator(presenter, screenFactory: self)
            let viewModel = TrashViewModel(coreData.viewContext, coordinator: coordinator)
            presenter.title = viewModel.title
            return TrashListView(viewModel: viewModel)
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
            let strategy = NoteViewModel.AddNoteStrategy(context, folder: folder, coordinator: coordinator, externalContent: externalContent)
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
                coreData.viewContext,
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
            let viewModel = ActionLinksListViewModel(context, coordinator: coordinator)
            presenter.title = viewModel.title
            return ListView(viewModel: viewModel)
        }
    }

    func makeActionLinkView(_ actionLink: ActionLink?, isEditMode: Bool, onAdded: @escaping (ActionLink) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinkViewCoordinator(presenter, screenFactory: self, onFinish: onAdded)
            let viewModel = ActionLinkViewModel(coreData, actionLink: actionLink, coordinator: coordinator)
            presenter.title = viewModel.title
            return ActionLinkView(viewModel: viewModel, isEditMode: isEditMode)
        }
    }

    func makePickSchemesListView(selectScheme: @escaping (Scheme) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeListViewCoordinator(presenter, screenFactory: self, onFinish: selectScheme)
            let strategy = SchemesListViewModel.PickSchemeStrategy(coordinator: coordinator)
            let viewModel = SchemesListViewModel(context, coordinator: coordinator, strategy: strategy)
            presenter.title = viewModel.title
            return ListView(viewModel: viewModel)
        }
    }

    func makeOpenSchemesListView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeListViewCoordinator(presenter, screenFactory: self)
            let strategy = SchemesListViewModel.EditSchemeStrategy(coordinator: coordinator)
            let viewModel = SchemesListViewModel(context, coordinator: coordinator, strategy: strategy)
            presenter.title = viewModel.title
            return ListView(viewModel: viewModel)
        }
    }

    func makeSchemeView(_ scheme: Scheme?, onFinish: @escaping () -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = BaseModalCoordinator(presenter, screenFactory: self, onFinish: onFinish)
            let schemeViewModel = SchemeViewModel(coreData, entity: scheme, coordinator: coordinator)
            presenter.title = schemeViewModel.title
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

    func makeDebugPanel() -> UIViewController {
        let vc = withPresenter { presenter in
            let coordinator = DebugPanelViewCoordinatorImplementation(presenter, screenFactory: self)
            let viewModel = DebugPanelViewModel(coreData, coordinator: coordinator)
            presenter.title = viewModel.title
            return DebugPanelView(viewModel: viewModel)
        }
        return UINavigationController(rootViewController: vc)
    }

    func makeDebugDuplicationView() -> UIViewController {
        UIHostingController(rootView: DebugDuplicationView(viewModel: DebugDuplicationViewModel(coreData.viewContext)))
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
