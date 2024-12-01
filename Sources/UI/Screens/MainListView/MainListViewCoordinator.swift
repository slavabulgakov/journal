final class MainListViewCoordinator: BaseCoordinator {
    func showFoldersList() {
        presenter.show(screenFactory.makeFoldersListView())
    }

    func showActionLinks() {
        presenter.show(screenFactory.makeActionLinksView())
    }

    func showTrash() {
        presenter.show(screenFactory.makeTrashView())
    }
}
