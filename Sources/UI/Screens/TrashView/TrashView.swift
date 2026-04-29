import SwiftUI
import CoreData

struct TrashView: View {
    @ObservedObject var viewModel: TrashViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Note>

    init(viewModel: TrashViewModel, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor<Note>(makeFetchRequest: viewModel.makeFetchRequestFactory(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

    var body: some View {
        ListView<TrashListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: [],
            footers: [],
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            viewContext: viewModel.viewContext
        )
        .errorAlert(error: $viewModel.error)
        .navigationTitle("Trash", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .notesSearchable(config: SearchTrashNotesConfig(), contextProvider: viewModel.contextProvider, onNoteTap: viewModel.tap)
    }
}
