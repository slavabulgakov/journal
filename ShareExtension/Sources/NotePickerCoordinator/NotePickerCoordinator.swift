import SwiftUI

@MainActor
final class NotePickerCoordinator {
    private let screenFactory: ScreenFactory
    private let onFinish: (Note?) -> Void
    private var navigationController: UINavigationController { notePickerViewController }
    private weak var shareRootViewController: ShareRootViewController?
    private lazy var notePickerViewController: UINavigationController = screenFactory.makeFoldersListView(coordinator: self)

    init(_ shareRootViewController: ShareRootViewController, screenFactory: ScreenFactory, onFinish: @escaping (Note?) -> Void) {
        self.shareRootViewController = shareRootViewController
        self.screenFactory = screenFactory
        self.onFinish = onFinish
    }

    func start() {
        shareRootViewController?.addContentViewController(vc: notePickerViewController)
        shareRootViewController?.view.bringSubviewToFront(notePickerViewController.view)
    }

    func showPicker() {
        shareRootViewController?.view.bringSubviewToFront(notePickerViewController.view)
    }
}

extension NotePickerCoordinator: FoldersListViewCoordinator {
    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeOpenFolderNotesListView(folder, coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeOpenAllNotesListView(coordinator: self))
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        log(log: "The method `\(#function)` is not supported in Share Extension.", type: .error)
    }
}

extension NotePickerCoordinator: SearchViewCoordinator, NotesListViewCoordinatorProtocol {
    func show(_ note: Note) {
        onFinish(note)
    }

    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {}

    func dismiss() {}

    func back() {
        onFinish(nil)
    }
}
