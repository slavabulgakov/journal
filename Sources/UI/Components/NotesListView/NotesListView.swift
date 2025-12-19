import SwiftUI

struct NotesListView: View {
    @StateObject var viewModel: NotesListViewModel
    @ObservedObject var syncMonitor: SyncMonitor

    init(
        content: NotesListViewModel.Content,
        swipeAction: ListViewSwipeAction<Note>,
        onTap: @escaping (Note) -> Void,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider,
        syncMonitor: SyncMonitor
    ) {
        let vm = NotesListViewModel(
            content: content,
            swipeAction: swipeAction,
            onTap: onTap,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider
        )
        _viewModel = StateObject(wrappedValue: vm)
        self.syncMonitor = syncMonitor
    }

    var body: some View {
        ListView<NoteListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            viewContext: viewModel.viewContext
        )
        .navigationTitle(viewModel.title, isSyncing: syncMonitor.isInProgress)
        .navigationBarTitleDisplayMode(.inline)
        .errorAlert(error: $viewModel.error)
    }
}

private extension View {
    @ViewBuilder
    func navigationTitle(_ string: String, isSyncing: Bool) -> some View {
        modifier(NavigationTitleAndSyncState(string: string, isSyncing: isSyncing))
    }
}

private struct NavigationTitleAndSyncState: ViewModifier {
    var string: String
    var isSyncing: Bool
    var stateString: String? {
        isSyncing ? "Syncing..." : nil
    }

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .navigationTitle(string)
                .navigationSubtitle(stateString ?? "Synced")
        } else {
            content.navigationTitle(stateString ?? string)
        }
    }
}
