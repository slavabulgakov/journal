import SwiftUI

@MainActor
final class ImportContentNotePickerCoordinator {
    enum Route: Hashable {
        case notesList(EntityID<Folder>)
        case allNotes
        case notesFolder
    }
    let serviceLocator: ServiceLocator
    let navigationState = NavigationState<Route>()
    private let onFinish: (PickedNote?) -> Void
    private weak var container: ImportContentContainer?
    private weak var notePickerViewController: UIViewController?

    init(_ container: ImportContentContainer, serviceLocator: ServiceLocator, onFinish: @escaping (PickedNote?) -> Void) {
        self.container = container
        self.serviceLocator = serviceLocator
        self.onFinish = onFinish
    }

    @ViewBuilder
    private func destination(_ route: Route) -> some View {
        switch route {
        case .notesList(let entity):
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .folder(entity), self)
        case .allNotes:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .allNotes, self)
        case .notesFolder:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .notes, self)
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
        return NavigationStackView.makeViewController(navigationState, content: view) { [weak self] route in
            self?.destination(route)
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
        navigationState.push(.notesList(.init(folder)))
    }

    func showAllNotes() {
        navigationState.push(.allNotes)
    }

    func showNotesFolder() {
        navigationState.push(.notesFolder)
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
