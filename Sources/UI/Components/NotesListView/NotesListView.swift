import SwiftUI
import CoreData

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
        syncMonitor: SyncMonitor,
        persistentContainer: NSPersistentContainer,
        analytics: AnalyticsManagerProtocol
    ) {
        let vm = NotesListViewModel(
            content: content,
            swipeAction: swipeAction,
            onTap: onTap,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider,
            analytics: analytics
        )
        _viewModel = StateObject(wrappedValue: vm)
        let monitor = EntityCountMonitor<Note>(makeFetchRequest: vm.makeFetchRequestFactory(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
        self.syncMonitor = syncMonitor
    }

    var body: some View {
        ListView<NotesListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headerItems: [],
            footersItems: [],
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            viewContext: viewModel.viewContext
        )
        .navigationTitle(verbatim: viewModel.title, isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .alert(error: $viewModel.error) {}
        .environment(\.isAllNotesFolder, viewModel.isAllNotesFolder)
    }
}
