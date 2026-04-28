import SwiftUI
import CoreData

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<CustomFieldDefinition>
    private var showDeleteAlert: Binding<Bool> {
        Binding(
            get: { actionLinkToDelete != nil },
            set: { value in
                if !value {
                    actionLinkToDelete = nil
                }
            }
        )
    }
    @State private var actionLinkToDelete: CustomFieldDefinition?

    init(viewModel: ActionLinksListViewModel, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor(makeFetchRequest: viewModel.makeFetchRequestFactory(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

    var body: some View {
        ListView<ActionLinkListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: { actionLink in
                actionLinkToDelete = actionLink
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
        .alert("Remove \"\(actionLinkToDelete?.name, default: "")\"?", isPresented: showDeleteAlert, presenting: actionLinkToDelete) { actionLink in
            Button("Delete", role: .destructive) {
                viewModel.delete(actionLink)
            }
            Button("Cancel", role: .cancel, action: {})
        } message: { _ in
            Text("Once deleted, this action link cannot be restored.")
        }
    }
}
