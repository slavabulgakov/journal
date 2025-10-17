import UIKit

final class FolderTemplatePickerCoordinator: BaseModalCoordinator<Note> {
    let screenFactory: ScreenFactory

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, onFinish: @escaping (Note?) -> Void) {
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeFolderTemplatePickerFoldersListScreen(coordinator: self)
        super.start(vc: vc)
    }
}

extension FolderTemplatePickerCoordinator: SearchViewCoordinator {
    func select(_ note: Note) {
        dismissAndReturn(note)
    }
}

extension FolderTemplatePickerCoordinator {
    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeFolderTemplatePickerNotesListScreen(.folder(folder), coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeFolderTemplatePickerNotesListScreen(.allNotes, coordinator: self))
    }

    func showNotesFolder() {
        navigationController.pushViewController(screenFactory.makeFolderTemplatePickerNotesListScreen(.notes, coordinator: self))
    }
}
