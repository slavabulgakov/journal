import SwiftUI

struct TrashView: View {
    @ObservedObject var viewModel: TrashViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Note>

    init(viewModel: TrashViewModel, syncMonitor: SyncMonitor) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        _entityCountMonitor = StateObject(wrappedValue: .init(fetchRequest: viewModel.makeFetchRequest(), viewContext: viewModel.viewContext))
    }

    var body: some View {
        ListView<TrashListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: [],
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            viewContext: viewModel.viewContext
        )
        .errorAlert(error: $viewModel.error)
        .navigationTitle("Trash", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .modifier(SearchNotesModifier(factory: SearchTrashNotesFetchRequestFactory(), contextProvider: viewModel.contextProvider, onTapNote: viewModel.tap))
    }
}
