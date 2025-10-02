import UIKit

final class FolderTemplatePickerCoordinator: BaseModalCoordinator<Note> {
    var childCoordinators = [AnyObject]()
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

extension FolderTemplatePickerCoordinator: NotesListViewCoordinatorProtocol, SearchViewCoordinator {
    func show(_ note: Note) {
        dismissAndReturn(note)
    }

    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {}
}

extension FolderTemplatePickerCoordinator: FoldersListViewCoordinator {
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {}

    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeNotesListView(folder, coordinator: self, buttons: [.cancel, .bottomAdd]))
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeNotesListView(nil, coordinator: self, buttons: [.cancel, .bottomAdd]))
    }
}
