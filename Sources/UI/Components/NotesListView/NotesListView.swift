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
