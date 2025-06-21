import SwiftUI

extension ScreenFactory {
    func makeFoldersListView(coordinator: FoldersListViewCoordinator & SearchViewCoordinator) -> UINavigationController {
        let viewModel = serviceLocator.make(factory: FoldersListViewModel.init, parameters: coordinator)
        let listView = ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: coordinator.back) {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.backward")
                            Text("Back")
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel", action: coordinator.back)
                }
            })
        let vc = makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
        return UINavigationController(rootViewController: vc)
    }

    func makeOpenNotesListView(_ folder: Folder?, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator, factory: some SearchNotesFetchRequestFactory) -> UIViewController {
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let listView = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withToolbarButton(title: "Cancel", onTap: coordinator.back)
        return makeHostingControllerWithSearchBar(listView, title: notesViewModel.title, factory: factory, coordinator: coordinator)
    }

    func makeShareContenView(coodinator: ShareContenViewCoordinatorProtocol) -> UINavigationController {
        let viewModel = serviceLocator.make(factory: ShareContenViewModel.init, parameters: coodinator)
        let vc = UIHostingController(rootView: ShareContenView(viewModel: viewModel), title: "Journal")
        return UINavigationController(rootViewController: vc)
    }

    func makeWebBrowser(_ url: Binding<URL?>, state: Published<ShareContentWebBrowserState?>, coordinator: ShareContenViewCoordinatorProtocol) -> UIViewController {
        let view = ShareContentWebBrowser(url, state: state, coordinator: coordinator)
        let vc = UIHostingController(rootView: view)
        return UINavigationController(rootViewController: vc)
    }
}
