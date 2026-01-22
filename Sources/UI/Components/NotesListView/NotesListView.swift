import SwiftUI

struct NotesListView: View {
    @StateObject var viewModel: NotesListViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Note>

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
        _entityCountMonitor = StateObject(wrappedValue: EntityCountMonitor<Note>(fetchRequest: vm.makeFetchRequest(), viewContext: vm.viewContext))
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
        .navigationTitle(viewModel.title, isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .errorAlert(error: $viewModel.error)
    }
}
