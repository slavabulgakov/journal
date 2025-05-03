@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showActionLinks()
    func showTrash()
}

extension RootCoordinator: MainListViewCoordinator {
    func showFoldersList() {
        navigationController.pushViewController(screenFactory.makeFoldersListView(coordinator: self))
    }

    func showActionLinks() {
        navigationController.pushViewController(screenFactory.makeActionLinksView(coordinator: self))
    }

    func showTrash() {
        navigationController.pushViewController(screenFactory.makeTrashView(coordinator: self))
    }
}
