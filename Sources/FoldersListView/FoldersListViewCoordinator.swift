import Combine

final class FoldersListViewCoordinator: BaseCoordinator {
    @MainActor
    func showNotes(_ showNotesModel: FoldersListViewModel.ShowNotesModel) {
        presenter.show(screenFactory.makeOpenNotesListView(showNotesModel.entity, shouldCreateNewNote: showNotesModel.shouldCreateNewNote))
    }

    @MainActor
    func showFolder(_ folder: Folder?) -> AnyPublisher<Folder, Never> {
        presenter.presentPicker { onEdited in
            screenFactory.makeFolderView(folder, onEdited: onEdited)
        }
    }
}
