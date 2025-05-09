import SwiftUI

final class NotePickerCoordinator: FoldersListViewCoordinator, SearchViewCoordinator, NotesListViewCoordinatorProtocol {
    let shareRootViewController: ShareRootViewController
    let screenFactory: ScreenFactory
    private var notePickerViewController: UINavigationController!
    let onFinish: (Note?) -> Void
    var childCoordinators = [AnyObject]()
    var navigationController: UINavigationController { notePickerViewController }

    init(shareRootViewController: ShareRootViewController, screenFactory: ScreenFactory, onFinish: @escaping (Note?) -> Void) {
        self.shareRootViewController = shareRootViewController
        self.screenFactory = screenFactory
        self.onFinish = onFinish
    }

    func start() {
        let vc = screenFactory.makeFoldersListView(coordinator: self)
        notePickerViewController = UINavigationController(rootViewController: vc)
        shareRootViewController.addContentViewController(vc: notePickerViewController)
        shareRootViewController.view.bringSubviewToFront(notePickerViewController.view)
    }

    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeOpenFolderNotesListView(folder, coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeOpenAllNotesListView(coordinator: self))
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {}

    func back() {
        onFinish(nil)
    }

    func show(_ note: Note) {
        onFinish(note)
    }

    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {}

    func dismiss() {}

    func showPicker() {
        shareRootViewController.view.bringSubviewToFront(notePickerViewController.view)
    }
}
