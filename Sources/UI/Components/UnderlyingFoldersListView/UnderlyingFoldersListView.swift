import SwiftUI

struct UnderlyingFoldersListView: View {
    @StateObject var viewModel: UnderlyingFoldersListViewModel

    init(
        swipeAction: ListViewSwipeAction<Folder>,
        headers: [ListViewHeader],
        title: String = "Folders",
        onTap: @escaping (Folder) -> Void,
        contextProvider: ContextProvider
    ) {
        let vm = UnderlyingFoldersListViewModel(
            swipeAction: swipeAction,
            onTap: onTap,
            title: title,
            headers: headers,
            contextProvider: contextProvider
        )
        _viewModel = StateObject(wrappedValue: vm)
    }

    init(
        swipeAction: ListViewSwipeAction<Folder>,
        onTap: @escaping (Folder) -> Void,
        onTapAllNotes: @escaping () -> Void,
        onTapNotes: @escaping () -> Void,
        contextProvider: ContextProvider
    ) {
        let headers: [ListViewHeader] = [
            .init(title: "All notes") {
                onTapAllNotes()
            },
            .init(title: "Notes") {
                onTapNotes()
            },
        ]
        self.init(swipeAction: swipeAction, headers: headers, onTap: onTap, contextProvider: contextProvider)
    }

    var body: some View {
        ListView<UnderlyingFoldersListViewModel, FolderListItemView>(viewModel: viewModel)
    }
}
