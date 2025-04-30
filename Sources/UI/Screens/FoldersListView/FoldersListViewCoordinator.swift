import UIKit

@MainActor
protocol FoldersListViewCoordinator {
    func showNotes(for folder: Folder)
    func showAllNotes()
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void)
}

extension RootCoordinator: FoldersListViewCoordinator {
    func showNotes(for folder: Folder) {
        navigationController.pushViewController(screenFactory.makeOpenFolderNotesListView(folder, coordinator: self), animated: true)
    }

    func showAllNotes() {
        navigationController.pushViewController(screenFactory.makeOpenAllNotesListView(coordinator: self), animated: true)
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        let modalNavigationController = UINavigationController(rootViewController: screenFactory.makeFolderView(folder, onEdited: onFinish))
        navigationController.present(modalNavigationController, animated: true)
    }
}
