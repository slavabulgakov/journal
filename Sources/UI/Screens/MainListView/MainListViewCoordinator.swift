final class MainListViewCoordinator: BaseCoordinator {
    @MainActor
    func showFoldersList() {
        presenter.show(screenFactory.makeFoldersListView())
    }

    @MainActor
    func showActionLinks() {
        presenter.show(screenFactory.makeActionLinksView())
    }

    @MainActor
    func showTrash() {
        presenter.show(screenFactory.makeTrashView())
    }
}
