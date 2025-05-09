import UIKit
extension ScreenFactory {
    func makeFoldersListView(coordinator: FoldersListViewCoordinator & SearchViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: FoldersListViewModel.init, parameters: coordinator)
        let listView = ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
            .withAddToolbarButton(onTap: viewModel.add)
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
    }

    func makeOpenNotesListView(_ folder: Folder?, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator, factory: some SearchNotesFetchRequestFactory) -> UIViewController {
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let listView = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withAddToolbarButton(onTap: notesViewModel.add)
        return makeHostingControllerWithSearchBar(listView, title: notesViewModel.title, factory: factory, coordinator: coordinator)
    }
}
