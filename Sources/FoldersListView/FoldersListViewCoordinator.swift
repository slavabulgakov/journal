import Combine

final class FoldersListViewCoordinator: BaseCoordinator {
    @MainActor
    func showNotes(_ showNotesModel: FoldersListViewModel.ShowNotesModel) {
        presenter.show(screenFactory.makeNotesView(showNotesModel.entity, shouldCreateNewNote: showNotesModel.shouldCreateNewNote))
    }

    @MainActor
    func editTemplate(_ listItem: FolderListItem?) -> AnyPublisher<Folder, Never> {
        presenter.presentPicker { onEdited in
            screenFactory.makeFolderView(listItem, onEdited: onEdited)
        }
    }
}
