import SwiftUI

@MainActor
final class ImportContentNotePickerCoordinator {
    let serviceLocator: ServiceLocator
    let navigator = NavigationStackCoordinator()
    private let onFinish: (PickedNote?) -> Void
    private weak var container: ImportContentContainer?
    private lazy var notePickerViewController = {
        let view = serviceLocator.make(factory: ImportContentNotePicker.FoldersListScreen.init, parameters: self)
        return navigator.makeViewController(content: view) { screen in
            self.destination(screen: screen)
        }
    }()

    init(_ сontainer: ImportContentContainer, serviceLocator: ServiceLocator, onFinish: @escaping (PickedNote?) -> Void) {
        self.container = сontainer
        self.serviceLocator = serviceLocator
        self.onFinish = onFinish
    }

    @ViewBuilder
    private func destination(screen: Screen) -> some View {
        switch screen {
        case .notesList(let id):
            let screenBuilder = serviceLocator.get(ScreenBuilder.self)
            screenBuilder.makeScreen(id: id) { (folder: Folder) -> ImportContentNotePicker.NotesListScreen in
                serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
            }
        case .allNotes:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
        case .notesFolder:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
        default:
            UnexpectedScreen(screen)
        }
    }

    func start() {
        container?.addContentViewController(vc: notePickerViewController)
        container?.bringSubviewToFront(notePickerViewController.view)
    }

    func showPicker() {
        container?.bringSubviewToFront(notePickerViewController.view)
    }
}

extension ImportContentNotePickerCoordinator {
    func showNotes(for folder: Folder) {
        navigator.push(.notesList(folder.objectID))
    }

    func showAllNotes() {
        navigator.push(.allNotes)
    }

    func showNotesFolder() {
        navigator.push(.notesFolder)
    }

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
