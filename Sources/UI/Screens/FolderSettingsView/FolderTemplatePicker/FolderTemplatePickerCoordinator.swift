import SwiftUI

final class FolderTemplatePickerCoordinator: BaseModalCoordinator2<Note> {
    let serviceLocator: ServiceLocator

    init(viewController: UIViewController, serviceLocator: ServiceLocator, onFinish: @escaping (Note?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let view = serviceLocator.make(factory: FolderTemplatePicker.FoldersListScreen.init, parameters: self)
        let serviceLocator = serviceLocator
        super.start(view: view) { screen in
            switch screen {
            case .notesList(let folder):
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
            case .allNotes:
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
            case .notesFolder:
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
            default:
                EmptyView()
            }
        }
    }
}

extension FolderTemplatePickerCoordinator: SearchViewCoordinator {
    func select(_ note: Note) {
        dismissAndReturn(note)
    }
}

extension FolderTemplatePickerCoordinator {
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
