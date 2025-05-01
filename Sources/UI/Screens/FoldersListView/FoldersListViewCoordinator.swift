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
        var coordinator: FolderViewCoordinator!
        coordinator = FolderViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, folder: folder, onFinish: { [weak self] folder in
            if let folder {
                onFinish(folder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
