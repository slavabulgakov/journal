import SwiftUI

final class FolderTemplatePickerCoordinator: RouteBaseModalCoordinator<Note, FolderTemplatePickerRoute> {
    let serviceLocator: ServiceLocator

    init(viewController: UIViewController, onFinish: @escaping (Note?) -> Void, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let view = serviceLocator.make(factory: FolderTemplatePicker.FoldersListScreen.init, parameters: self)
        super.start(view: view) { [serviceLocator] route in
            switch route {
            case .notesList(let id):
                let config = serviceLocator.make(factory: SearchRegularFolderConfig.init, parameters: id)
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .folder(id), self, config)

            case .allNotes:
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesConfig())
            case .notesFolder:
                serviceLocator.make(factory: FolderTemplatePicker.NotesListScreen.init, parameters: .notes, self, SearchNotesFolderConfig())
            }
        }
    }

    func select(_ note: Note) {
        dismissAndReturn(note)
    }
}

extension FolderTemplatePickerCoordinator {
    func showNotes(for folder: Folder) {
        navigationState.push(.notesList(.init(folder)))
    }

    func showAllNotes() {
        navigationState.push(.allNotes)
    }

    func showNotesFolder() {
        navigationState.push(.notesFolder)
    }
}
