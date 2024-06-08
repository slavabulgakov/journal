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
            return ListView(viewModel: templatesListViewModel)
        })
    }

    func makeFoldersListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = FoldersListViewCoordinator(presenter, screenFactory: self)
            let viewModel = FoldersListViewModel(context: context, coordinator: coordinator)
            return ListView(viewModel: viewModel)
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
            return ListView(viewModel: notesViewModel)
        })
    }

    func makePickNotesView(selectNote: @escaping (Note) -> Void) -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = NotesListViewCoordinator(presenter, screenFactory: self, selectNote: selectNote)
            let strategy = NotesListViewModel.PickNoteStrategy(coordinator: coordinator)
            let notesViewModel = NotesListViewModel(
                coreData: coreData,
                coordinator: coordinator,
                strategy: strategy
            )
            return ListView(viewModel: notesViewModel)
        })
    }

    func makeTrashView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TrashViewCoordinator(presenter, screenFactory: self)
            let viewModel = TrashViewModel(context: coreData.viewContext, coordinator: coordinator)
            return TrashListView(viewModel: viewModel)
        })
    }

    func makeEditNoteView(_ note: Note) -> UIViewController {
        withPresenter { presenter in
            let coordinator = NoteViewCoordinator(presenter, screenFactory: self)
            let strategy = NoteViewModel.OpenNoteStrategy(coreData, note: note, coordinator: coordinator)
            let noteViewModel = NoteViewModel(strategy)
            return NoteView(viewModel: noteViewModel)
        }
    }
    
    func makeAddNoteView(_ folder: Folder?, onAdded: @escaping (Note) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = NoteViewCoordinator(presenter, screenFactory: self)
            let strategy = NoteViewModel.AddNoteStrategy(context, folder: folder, coordinator: coordinator, onAdded: onAdded)
            let noteViewModel = NoteViewModel(strategy)
            return NoteView(viewModel: noteViewModel)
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
            return TemplateView(viewModel: templateViewModel)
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
            return FolderView(viewModel: viewModel)
        }
    }

    func makeActionLinksView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinksListViewCoordinator(presenter, screenFactory: self)
            let viewModel = ActionLinksListViewModel(context: context, coordinator: coordinator)
            return ListView(viewModel: viewModel)
        }
    }

    func makeActionLinkView(_ actionLink: ActionLink?, isEditMode: Bool, onAdded: @escaping (ActionLink) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinkViewCoordinator(presenter, screenFactory: self, onAdded: onAdded)
            let viewModel = ActionLinkViewModel(coreData: coreData, actionLink: actionLink, isEditMode: isEditMode, coordinator: coordinator)
            return ActionLinkView(viewModel: viewModel)
        }
    }

    func makePickSchemesListView(selectScheme: @escaping (Scheme) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeListViewCoordinator(presenter, screenFactory: self, selectScheme: selectScheme)
            let strategy = SchemesListViewModel.PickSchemeStrategy(coordinator: coordinator)
            let viewModel = SchemesListViewModel(context: context, coordinator: coordinator, strategy: strategy)
            return ListView(viewModel: viewModel)
        }
    }

    func makeOpenSchemesListView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeListViewCoordinator(presenter, screenFactory: self)
            let strategy = SchemesListViewModel.EditSchemeStrategy(coordinator: coordinator)
            let viewModel = SchemesListViewModel(context: context, coordinator: coordinator, strategy: strategy)
            return ListView(viewModel: viewModel)
        }
    }

    func makeSchemeView(_ scheme: Scheme?, onFinish: @escaping (_ saved: Bool) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemeViewCoordinator(presenter, screenFactory: self, onFinish: onFinish)
            let schemeViewModel = SchemeViewModel(coreData: coreData, entity: scheme, coordinator: coordinator)
            return SchemeView(viewModel: schemeViewModel)
        }
    }

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = MainListViewCoordinator(presenter, screenFactory: self)
            let mainViewModel = MainListViewModel(coordinator: coordinator)
            return MainListView(viewModel: mainViewModel)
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
        let vc = withPresenter { presenter in
            let coordinator = DebugPanelViewCoordinatorImplementation(presenter, screenFactory: self)
            let viewModel = DebugPanelViewModel(coreData, coordinator: coordinator)
            return DebugPanelView(viewModel: viewModel)
        }
        return UINavigationController(rootViewController: vc)
    }
    
    func makeDebugDuplicationView() -> UIViewController {
        UIHostingController(rootView: DebugDuplicationView(viewModel: DebugDuplicationViewModel(coreData.viewContext)))
    }
}
