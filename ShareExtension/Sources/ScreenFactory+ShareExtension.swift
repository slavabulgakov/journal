import SwiftUI

extension ScreenFactory {
    func makeFoldersListView(coordinator: FoldersListViewCoordinator & SearchViewCoordinator) -> UIViewController {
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
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
    }

    func makeOpenNotesListView(_ folder: Folder?, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator, factory: some SearchNotesFetchRequestFactory) -> UIViewController {
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let listView = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withToolbarButton(title: "Cancel", onTap: coordinator.back)
        return makeHostingControllerWithSearchBar(listView, title: notesViewModel.title, factory: factory, coordinator: coordinator)
    }

    func makeShareContenView(coodinator: ShareContenViewCoordinator) -> UINavigationController {
        let viewModel = serviceLocator.make(factory: ShareContenViewModel.init, parameters: coodinator)
        let vc = UIHostingController(rootView: ShareContenView(viewModel: viewModel), title: "Journal")
        return UINavigationController(rootViewController: vc)
    }

    func makeBrowser(_ url: Binding<URL?>, coordinator: ShareContenViewCoordinator) -> UIViewController {
        let view = WebView(url: url, onContentChange: { _ in })
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close", action: { coordinator.dismissBrowser(nil) })
                }
            })
        let vc = UIHostingController(rootView: view)
        return UINavigationController(rootViewController: vc)
    }
}
