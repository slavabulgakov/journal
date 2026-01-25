import SwiftUI
import CoreData

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<ActionLink>

    init(viewModel: ActionLinksListViewModel, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor(makeFetchRequest: viewModel.makeFetchRequest, persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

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
        .navigationTitle("Action Links", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .errorAlert(error: $viewModel.error)
    }
}
