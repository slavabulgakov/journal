final class FoldersListViewCoordinator: BaseCoordinator {
    func showNotes(for folder: Folder?) {
        presenter.show(screenFactory.makeOpenNotesListView(folder))
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void){
        presenter.present(screenFactory.makeFolderView(folder, onEdited: onFinish))
    }
}
