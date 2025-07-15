import UIKit

@MainActor
final class ShareContentNotePickerCoordinator {
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    var navigationController: UINavigationController {
        notePickerViewController
    }
    private let onFinish: (PickedNote?) -> Void
    private weak var shareContentContainer: ShareContentContainer?
    private lazy var notePickerViewController = {
        let vc = screenFactory.makeFoldersListView(coordinator: self, buttons: [.back, .cancel])
        return UINavigationController(rootViewController: vc)
    }()

    init(_ shareContentContainer: ShareContentContainer, screenFactory: ScreenFactory, onFinish: @escaping (PickedNote?) -> Void) {
        self.shareContentContainer = shareContentContainer
        self.screenFactory = screenFactory
        self.onFinish = onFinish
    }

    func start() {
        shareContentContainer?.addContentViewController(vc: notePickerViewController)
        shareContentContainer?.bringSubviewToFront(notePickerViewController.view)
    }

    func showPicker() {
        shareContentContainer?.bringSubviewToFront(notePickerViewController.view)
    }
}

extension ShareContentNotePickerCoordinator: FoldersListViewCoordinator {
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {}

    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeNotesListView(folder, coordinator: self, buttons: [.cancel, .bottomAdd]))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeNotesListView(nil, coordinator: self, buttons: [.cancel, .bottomAdd]))
    }
}

extension ShareContentNotePickerCoordinator: SearchViewCoordinator, NotesListViewCoordinatorProtocol {
    func show(_ note: Note) {
        onFinish(.note(note))
    }

    func dismiss() {
        onFinish(nil)
    }

    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        if let folder {
            self.onFinish(.newNoteIn(folder))
        }
    }
}
