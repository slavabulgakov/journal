@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showActionLinks()
    func showTrash()
}

extension RootCoordinator: MainListViewCoordinator {
    func showFoldersList() {
        navigationController.pushViewController(screenFactory.makeFoldersListView(coordinator: self), animated: true)
    }

    func showActionLinks() {
        navigationController.pushViewController(screenFactory.makeActionLinksView(coordinator: self), animated: true)
    }

    func showTrash() {
        navigationController.pushViewController(screenFactory.makeTrashView(coordinator: self), animated: true)
    }
}
