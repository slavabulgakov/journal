import SwiftUI

struct TrashView: View {
    @ObservedObject var viewModel: TrashViewModel
    @ObservedObject var syncMonitor: SyncMonitor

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
        .navigationTitle("Trash", isSyncing: syncMonitor.isInProgress)
        .modifier(SearchNotesModifier(factory: SearchTrashNotesFetchRequestFactory(), contextProvider: viewModel.contextProvider, onTapNote: viewModel.tap))
    }
}
