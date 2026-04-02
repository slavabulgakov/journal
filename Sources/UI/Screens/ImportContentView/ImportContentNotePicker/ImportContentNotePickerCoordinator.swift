import SwiftUI

@MainActor
final class ImportContentNotePickerCoordinator {
    let serviceLocator: ServiceLocator
    let router = Router()
    private let onFinish: (PickedNote?) -> Void
    private weak var container: ImportContentContainer?
    private weak var notePickerViewController: UIViewController?

    init(_ сontainer: ImportContentContainer, serviceLocator: ServiceLocator, onFinish: @escaping (PickedNote?) -> Void) {
        self.container = сontainer
        self.serviceLocator = serviceLocator
        self.onFinish = onFinish
    }

    @ViewBuilder
    private func destination(screen: Screen) -> some View {
        switch screen {
        case .notesList(let entity):
            let factory = serviceLocator.make(factory: SearchRealFolderFetchRequestFactory.init, parameters: entity)
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .folder(entity), self, factory)
        case .allNotes:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
        case .notesFolder:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
        default:
            UnexpectedScreen(screen)
        }
    }

    func start() {
        let notePickerViewController = makeNotePickerViewController()
        container?.addContentViewController(vc: notePickerViewController)
        container?.bringSubviewToFront(notePickerViewController.view)
        self.notePickerViewController = notePickerViewController
    }

    private func makeNotePickerViewController() -> UIViewController {
        let view = serviceLocator.make(factory: ImportContentNotePicker.FoldersListScreen.init, parameters: self)
        return router.makeViewController(content: view) { [weak self] screen in
            self?.destination(screen: screen)
        }
    }

    private func finish(_ pickedNote: PickedNote?) {
        onFinish(pickedNote)
        guard let notePickerViewController else { return }
        container?.removeContentViewController(vc: notePickerViewController)
        self.notePickerViewController = nil
    }
}

extension ImportContentNotePickerCoordinator {
    func showNotes(for folder: Folder) {
        router.push(.notesList(.init(folder)))
    }

    func showAllNotes() {
        router.push(.allNotes)
    }

    func showNotesFolder() {
        router.push(.notesFolder)
    }

    func select(_ note: EntityID<Note>) {
        finish(.note(note))
    }

    func dismiss() {
        finish(nil)
    }

    func createNewNote(in folder: EntityID<Folder>?) {
        finish(folder.map({ PickedNote.newNoteIn($0) }))
    }
}
