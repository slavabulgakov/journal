final class FoldersListViewCoordinator: BaseCoordinator {
    func showNotes(for folder: Folder) {
        presenter.show(screenFactory.makeOpenFolderNotesListView(folder))
    }

    func showAllNotes() {
        presenter.show(screenFactory.makeOpenAllNotesListView())
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void){
        presenter.present(screenFactory.makeFolderView(folder, onEdited: onFinish))
    }
}
