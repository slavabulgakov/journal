import UIKit

@MainActor
final class NotePickerCoordinator {
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    var navigationController: UINavigationController {
        notePickerViewController
    }
    private let onFinish: (PickedNote?) -> Void
    private weak var сontainer: ImportContentContainer?
    private lazy var notePickerViewController = {
        let vc = screenFactory.makeFoldersListView(coordinator: self, buttons: [.back, .cancel])
        return UINavigationController(rootViewController: vc)
    }()

    init(_ сontainer: ImportContentContainer, screenFactory: ScreenFactory, onFinish: @escaping (PickedNote?) -> Void) {
        self.сontainer = сontainer
        self.screenFactory = screenFactory
        self.onFinish = onFinish
    }

    func start() {
        сontainer?.addContentViewController(vc: notePickerViewController)
        сontainer?.bringSubviewToFront(notePickerViewController.view)
    }

    func showPicker() {
        сontainer?.bringSubviewToFront(notePickerViewController.view)
    }
}

extension NotePickerCoordinator: FoldersListViewCoordinator {
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {}

    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeNotesListView(.folder(folder), coordinator: self, buttons: [.cancel, .bottomAdd]))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeNotesListView(.allNotes, coordinator: self, buttons: [.cancel, .bottomAdd]))
    }

    func showNotesFolder() {
        navigationController.pushViewController(screenFactory.makeNotesListView(.notes, coordinator: self, buttons: [.cancel, .bottomAdd]))
    }
}

extension NotePickerCoordinator: SearchViewCoordinator, NotesListViewCoordinatorProtocol {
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

    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {}
}
