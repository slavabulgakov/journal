final class FoldersListViewCoordinator: BaseCoordinator {
    func showNotes(_ showNotesModel: FoldersListViewModel.ShowNotesModel) {
        presenter.show(screenFactory.makeOpenNotesListView(showNotesModel.entity, shouldCreateNewNote: showNotesModel.shouldCreateNewNote))
    }

    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void){
        presenter.present(screenFactory.makeFolderView(folder, onEdited: onFinish))
    }
}
