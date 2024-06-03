final class MainListViewCoordinator: BaseCoordinator {
    @MainActor 
    func showTemplatesList() {
        presenter.show(screenFactory.makeTemplatesListView())
    }

    @MainActor
    func showFoldersList() {
        presenter.show(screenFactory.makeFoldersListView())
    }

    @MainActor
    func showActionLinks() {
        presenter.show(screenFactory.makeActionLinksView())
    }

    @MainActor
    func showSchemesList() {
        presenter.show(screenFactory.makeOpenSchemesListView())
    }

    @MainActor
    func showTrash() {
        presenter.show(screenFactory.makeTrashView())
    }
}
