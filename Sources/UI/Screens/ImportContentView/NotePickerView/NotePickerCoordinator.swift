import UIKit

@MainActor
final class NotePickerCoordinator {
    let screenFactory: ScreenFactory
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
        navigationController.pushViewController(screenFactory.makeNotePickerView(.folder(folder), coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeNotePickerView(.allNotes, coordinator: self))
    }

    func showNotesFolder() {
        navigationController.pushViewController(screenFactory.makeNotePickerView(.notes, coordinator: self))
    }
}

extension NotePickerCoordinator: SearchViewCoordinator {
    func select(_ note: Note) {
        onFinish(.note(note))
    }

    func dismiss() {
        onFinish(nil)
    }

    func createNewNote(in folder: Folder?) {
        if let folder {
            self.onFinish(.newNoteIn(folder))
        }
    }
}
