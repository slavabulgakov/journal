import UIKit

@MainActor
final class ImportContentNotePickerCoordinator {
    let screenFactory: ScreenFactory
    var navigationController: UINavigationController {
        notePickerViewController
    }
    private let onFinish: (PickedNote?) -> Void
    private weak var сontainer: ImportContentContainer?
    private lazy var notePickerViewController = {
        let vc = screenFactory.makeImportContentNotePickerFoldersListScreen(coordinator: self)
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

extension ImportContentNotePickerCoordinator {
    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeImportContentNotesListScreen(.folder(folder), coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeImportContentNotesListScreen(.allNotes, coordinator: self))
    }

    func showNotesFolder() {
        navigationController.pushViewController(screenFactory.makeImportContentNotesListScreen(.notes, coordinator: self))
    }
}

extension ImportContentNotePickerCoordinator: SearchViewCoordinator {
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
