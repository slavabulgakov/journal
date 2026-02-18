import SwiftUI
import CoreData

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<ActionLink>
    @State private var showDeleteAlert = false
    @State private var deletingActionLink: ActionLink?

    init(viewModel: ActionLinksListViewModel, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor(fetchRequest: viewModel.makeFetchRequest(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

    var body: some View {
        ListView<ActionLinkListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: { actionLink in
                deletingActionLink = actionLink
                showDeleteAlert = true
            },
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
        .alert("Remove \"\(deletingActionLink?.name, default: "")\"?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let deletingActionLink {
                    viewModel.delete(deletingActionLink)
                    self.deletingActionLink = nil
                } else {
                    log(.unexpected())
                }
            }
            Button("Cancel", role: .cancel, action: {})
        } message: {
            Text("Once deleted, this action link cannot be restored.")
        }
    }
}
