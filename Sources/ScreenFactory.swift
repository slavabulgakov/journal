import CoreData
import UIKit
import SwiftUI

@MainActor
final class ScreenFactory {
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }

    init(coreData: CoreData) {
        self.coreData = coreData
    }

    func makeTemplatesListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TemplatesListViewCoordinator(presenter, screenFactory: self)
            let templatesListViewModel = TemplatesListViewModel(context: context, coordinator: coordinator)
            return UIHostingController(rootView: ListView(viewModel: templatesListViewModel), title: templatesListViewModel.title)
        })
    }

    func makeFoldersListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = FoldersListViewCoordinator(presenter, screenFactory: self)
            let viewModel = FoldersListViewModel(context: context, coordinator: coordinator)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        })
    }

    func makeOpenNotesListView(_ folder: Folder?, shouldCreateNewNote: Bool) -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = NotesListViewCoordinator(presenter, screenFactory: self)
            let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder, shouldCreateNewNote: shouldCreateNewNote)
            let notesViewModel = NotesListViewModel(
                coreData: coreData,
                coordinator: coordinator,
                strategy: strategy
            )
            return UIHostingController(rootView: ListView(viewModel: notesViewModel), title: notesViewModel.title)
        })
    }

    func makePickNotesView(selectNote: @escaping (Note) -> Void) -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = NotesListViewCoordinator(presenter, screenFactory: self)
            let strategy = NotesListViewModel.PickNoteStrategy(selectNote: selectNote)
            let notesViewModel = NotesListViewModel(
                coreData: coreData,
                coordinator: coordinator,
                strategy: strategy
            )
            return UIHostingController(rootView: ListView(viewModel: notesViewModel), title: notesViewModel.title)
        })
    }

    func makeTrashView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TrashViewCoordinator(presenter, screenFactory: self)
            let viewModel = TrashViewModel(context: coreData.viewContext, coordinator: coordinator)
            return UIHostingController(rootView: TrashListView(viewModel: viewModel), title: viewModel.title)
        })
    }

    func makeEditNoteView(_ note: Note) -> UIViewController {
        withPresenter { presenter in
            let coordinator = NoteViewCoordinator(presenter, screenFactory: self)
            let strategy = NoteViewModel.OpenNoteStrategy(coreData, note: note, coordinator: coordinator)
            let noteViewModel = NoteViewModel(strategy)
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }
    
    func makeAddNoteView(_ folder: Folder?, onAdded: @escaping (Note) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = NoteViewCoordinator(presenter, screenFactory: self)
            let strategy = NoteViewModel.AddNoteStrategy(context, folder: folder, coordinator: coordinator, onAdded: onAdded)
            let noteViewModel = NoteViewModel(strategy)
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }

    func makeTemplateView(_ template: Template?, onEdited: @escaping (Template) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = TemplateViewCoordinatorImplementation(presenter, screenFactory: self)
            let templateViewModel = TemplateViewModel(
                coreData: coreData,
                entity: template,
                onEdited: onEdited,
                coordinator: coordinator
            )
            return UIHostingController(rootView: TemplateView(viewModel: templateViewModel), title: templateViewModel.title)
        }
    }

    func makeFolderView(_ folder: Folder?, onEdited: @escaping (Folder) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = FolderViewCoordinator(presenter, screenFactory: self, onEdited: onEdited)
            let viewModel = FolderViewModel(
                context: coreData.viewContext,
                coordinator: coordinator, 
                folder: folder
            )
            return UIHostingController(rootView: FolderView(viewModel: viewModel), title: viewModel.folderName)
        }
    }

    func makeActionLinksView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinksListViewCoordinator(presenter, screenFactory: self)
            let viewModel = ActionLinksListViewModel(context: context, coordinator: coordinator)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeActionLinkView(_ actionLink: ActionLink?, isEditMode: Bool, onAdded: @escaping (ActionLink) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinkViewCoordinator(presenter, screenFactory: self)
            let viewModel = ActionLinkViewModel(coreData: coreData, actionLink: actionLink, isEditMode: isEditMode, coordinator: coordinator, onAdded: onAdded)
            let actionLinkView = ActionLinkView(viewModel: viewModel)
            return UIHostingController(rootView: actionLinkView, title: viewModel.title)
        }
    }

    func makePickSchemesListView(selectScheme: @escaping (Scheme) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeListViewCoordinator(presenter, screenFactory: self)
            let strategy = SchemesListViewModel.PickSchemeStrategy(selectScheme: selectScheme)
            let viewModel = SchemesListViewModel(context: context, coordinator: coordinator, strategy: strategy)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeOpenSchemesListView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeListViewCoordinator(presenter, screenFactory: self)
            let strategy = SchemesListViewModel.EditSchemeStrategy(coordinator: coordinator)
            let viewModel = SchemesListViewModel(context: context, coordinator: coordinator, strategy: strategy)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeSchemeView(_ scheme: Scheme?, onFinish: @escaping (_ saved: Bool) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeViewCoordinator(presenter, screenFactory: self, onFinish: onFinish)
            let schemeViewModel = SchemeViewModel(coreData: coreData, entity: scheme, coordinator: coordinator)
            return UIHostingController(rootView: SchemeView(viewModel: schemeViewModel), title: schemeViewModel.title)
        }
    }

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = MainListViewCoordinator(presenter, screenFactory: self)
            let mainViewModel = MainListViewModel(coordinator: coordinator)
            return UIHostingController(rootView: MainListView(viewModel: mainViewModel), title: mainViewModel.title)
        })
    }
    
    func makeInitialViewController() -> UIViewController {
        let viewControllers = [makeMainView(), makeFoldersListView()]
        let nc = UINavigationController()
        nc.setViewControllers(viewControllers, animated: false)
        return nc
    }
    
    func makeQuickLookPreviewController(url: URL) -> UIViewController {
        QuickLookPreviewController(url: url)
    }
    
    func makeDebugPanel() -> UIViewController {
        withPresenter { presenter in
            let coordinator = DebugPanelViewCoordinatorImplementation(presenter, screenFactory: self)
            let viewModel = DebugPanelViewModel(coreData, coordinator: coordinator)
            let nc = UINavigationController()
            nc.setViewControllers([UIHostingController(rootView: DebugPanelView(viewModel: viewModel))], animated: false)
            return nc
        }
    }
    
    func makeDebugDuplicationView() -> UIViewController {
        UIHostingController(rootView: DebugDuplicationView(viewModel: DebugDuplicationViewModel(coreData.viewContext)))
    }
}
