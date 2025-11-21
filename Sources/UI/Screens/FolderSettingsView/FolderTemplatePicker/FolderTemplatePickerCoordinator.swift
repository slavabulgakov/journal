import SwiftUI

final class FolderTemplatePickerCoordinator: BaseModalCoordinator<Note> {
    let serviceLocator: ServiceLocator

    init(viewController: UIViewController, onFinish: @escaping (Note?) -> Void, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let view = serviceLocator.make(factory: FolderTemplatePicker.FoldersListScreen.init, parameters: self)
        super.start(view: view) { [serviceLocator] screen in
            switch screen {
            case .notesList(let id):
                let folder = id.object(from: serviceLocator)
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .folder(folder), self, SearchFolderNotesFetchRequestFactory(folder))
            case .allNotes:
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesFetchRequestFactory())
            case .notesFolder:
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .notes, self, SearchNotesFolderFetchRequestFactory())
            default:
                UnexpectedScreen(screen)
            }
        }
    }

    func select(_ note: Note) {
        dismissAndReturn(note)
    }
}

extension FolderTemplatePickerCoordinator {
    func showNotes(for folder: Folder) {
        navigator.push(.notesList(.init(folder)))
    }

    func showAllNotes() {
        navigator.push(.allNotes)
    }

    func showNotesFolder() {
        navigator.push(.notesFolder)
    }
}
