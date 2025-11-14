import SwiftUI

@MainActor
final class ImportContentNotePickerCoordinator {
    let screenFactory: ScreenFactory
    let navigator = NavigationStackCoordinator()
    private let onFinish: (PickedNote?) -> Void
    private weak var сontainer: ImportContentContainer?
    private lazy var notePickerViewController = {
        let view = screenFactory.serviceLocator.make(factory: ImportContentNotePicker.FoldersListScreen.init, parameters: self)
        return navigator.makeViewController(content: view) { screen in
            self.destination(screen: screen)
        }
    }()

    init(_ сontainer: ImportContentContainer, screenFactory: ScreenFactory, onFinish: @escaping (PickedNote?) -> Void) {
        self.сontainer = сontainer
        self.screenFactory = screenFactory
        self.onFinish = onFinish
    }

    @ViewBuilder
    private func destination(screen: Screen) -> some View {
        let serviceLocator = screenFactory.serviceLocator
        switch screen {
        case .notesList(let folder):
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
        case .allNotes:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
        case .notesFolder:
            serviceLocator.make(factory: ImportContentNotePicker.NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
        default:
            EmptyView()
        }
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
        navigator.push(.notesList(folder))
    }

    func showAllNotes() {
        navigator.push(.allNotes)
    }

    func showNotesFolder() {
        navigator.push(.notesFolder)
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
