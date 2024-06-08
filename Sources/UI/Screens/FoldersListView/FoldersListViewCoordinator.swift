final class FoldersListViewCoordinator: BaseCoordinator {
    @MainActor
    func showNotes(_ showNotesModel: FoldersListViewModel.ShowNotesModel) {
        presenter.show(screenFactory.makeOpenNotesListView(showNotesModel.entity, shouldCreateNewNote: showNotesModel.shouldCreateNewNote))
    }

    @MainActor
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void){
        presenter.presentModal(screenFactory.makeFolderView(folder, onEdited: onFinish))
    }
}
