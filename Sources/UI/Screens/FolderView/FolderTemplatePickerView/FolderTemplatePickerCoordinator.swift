import UIKit

final class FolderTemplatePickerCoordinator: BaseModalCoordinator<Note> {
    let screenFactory: ScreenFactory

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, onFinish: @escaping (Note?) -> Void) {
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeFoldersListView(coordinator: self, buttons: .cancel)
        super.start(vc: vc)
    }
}

extension FolderTemplatePickerCoordinator: SearchViewCoordinator {
    func select(_ note: Note) {
        dismissAndReturn(note)
    }
}

extension FolderTemplatePickerCoordinator: FoldersListViewCoordinator {
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {}

    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeFolderTemplatePickerView(.folder(folder), coordinator: self))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeFolderTemplatePickerView(.allNotes, coordinator: self))
    }

    func showNotesFolder() {
        navigationController.pushViewController(screenFactory.makeFolderTemplatePickerView(.notes, coordinator: self))
    }
}
