import SwiftUI

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel
    @ObservedObject var syncMonitor: SyncMonitor

    var body: some View {
        ListView<ActionLinkListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            viewContext: viewModel.viewContext
        )
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Add", systemImage: "plus", action: viewModel.add)
                    Button("Import", systemImage: "square.and.arrow.down", action: viewModel.showGallery)
                }
            }
        })
        .navigationTitle("Action Links", isSyncing: syncMonitor.isInProgress)
        .errorAlert(error: $viewModel.error)
    }
}
