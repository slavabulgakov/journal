import CoreData
import UIKit
import SwiftUI
import Combine

@MainActor
final class ScreenFactory {
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }

    init(coreData: CoreData) {
        self.coreData = coreData
    }

    func makeTemplatesListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TemplatesListViewCoordinator(presenter: presenter, screenFactory: self)
            let templatesListViewModel = TemplatesListViewModel(context: context, coordinator: coordinator)
            return UIHostingController(rootView: ListView(viewModel: templatesListViewModel), title: templatesListViewModel.title)
        })
    }

    func makeFoldersListView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = FoldersListViewCoordinator(presenter: presenter, screenFactory: self)
            let viewModel = FoldersListViewModel(context: context, coordinator: coordinator)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        })
    }

    func makeNotesView(_ folder: Folder, shouldCreateNewNote: Bool) -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = NotesListViewCoordinator(presenter: presenter, screenFactory: self)
            let notesViewModel = NotesListViewModel(
                coreData: coreData,
                folder: folder,
                shouldCreateNewNote: shouldCreateNewNote,
                coordinator: coordinator
            )
            return UIHostingController(rootView: ListView(viewModel: notesViewModel), title: notesViewModel.title)
        })
    }

    func makeTrashView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = TrashViewCoordinator(presenter: presenter, screenFactory: self)
            let viewModel = TrashViewModel(context: coreData.viewContext, coordinator: coordinator)
            return UIHostingController(rootView: TrashListView(viewModel: viewModel), title: viewModel.title)
        })
    }

    func makeEditNoteView(_ note: Note) -> UIViewController {
        withPresenter { presenter in
            let coordinator = EditNoteViewCoordinator(presenter: presenter, screenFactory: self)
            let operation = EditNoteViewModelOperation(coreData: coreData, note: note, coordinator: coordinator)
            let noteViewModel = EditNoteViewModel(context: context, operation: operation)
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }
    
    func makeAddNoteView(_ folder: Folder, onAdded: @escaping (Note) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = AddNoteViewCoordinator(presenter: presenter, screenFactory: self)
            let operation = AddNoteViewModelOperation(context: context, folder: folder, coordinator: coordinator, onAdded: onAdded)
            let noteViewModel = EditNoteViewModel(context: context, operation: operation)
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }

    func makeTemplateView(_ templateListItem: TemplateListItem?, onEdited: @escaping (Template) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = TemplateViewCoordinatorImplementation(presenter: presenter, screenFactory: self)
            let templateViewModel = TemplateViewModel(
                coreData: coreData,
                entity: templateListItem?.entity,
                onEdited: onEdited,
                coordinator: coordinator
            )
            return UIHostingController(rootView: TemplateView(viewModel: templateViewModel), title: templateViewModel.title)
        }
    }

    func makeFolderView(_ folderListItem: FolderListItem?, onEdited: @escaping (Folder) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = FolderViewCoordinator(presenter: presenter, screenFactory: self)
            let viewModel = FolderViewModel(
                context: coreData.viewContext,
                coordinator: coordinator, 
                entity: folderListItem?.entity,
                onEdited: onEdited
            )
            return UIHostingController(rootView: FolderView(viewModel: viewModel), title: viewModel.folderName)
        }
    }

    func makeActionLinksView() -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinksListViewCoordinator(presenter: presenter, screenFactory: self)
            let viewModel = ActionLinksListViewModel(context: context, coordinator: coordinator)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeActionLinkView(_ item: ActionLinksListItem?, isEditMode: Bool, onAdded: @escaping (ActionLinksListItem) -> Void) -> UIViewController {
        withPresenter { presenter in
            let coordinator = ActionLinkViewCoordinator(presenter: presenter, screenFactory: self)
            let viewModel = ActionLinkViewModel(coreData: coreData, item: item, isEditMode: isEditMode, coordinator: coordinator, onAdded: onAdded)
            let actionLinkView = ActionLinkView(viewModel: viewModel)
            return UIHostingController(rootView: actionLinkView, title: viewModel.title)
        }
    }

    func makeSchemesListView(selectScheme: ((SchemeListItem) -> Void)?) -> UIViewController {
        withPresenter { presenter in
            let coordinator = SchemePickerListViewCoordinator(presenter: presenter, screenFactory: self)
            let viewModel = SchemesListViewModel(coreData: coreData, coordinator: coordinator, selectScheme: selectScheme)
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeSchemeView(_ schemeListItem: SchemeListItem?, back: @escaping () -> Void) -> UIViewController {
        let schemeViewModel = SchemeViewModel(coreData: coreData, entity: schemeListItem?.entity, back: back)
        return UIHostingController(rootView: SchemeView(viewModel: schemeViewModel), title: schemeViewModel.title)
    }

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let coordinator = MainListViewCoordinator(presenter: presenter, screenFactory: self)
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
            let coordinator = DebugPanelViewCoordinatorImplementation(presenter: presenter, screenFactory: self)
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
