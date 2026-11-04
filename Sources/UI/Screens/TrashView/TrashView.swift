import SwiftUI
import CoreData

struct TrashView: View {
    @ObservedObject var viewModel: TrashViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<Note>
    @State private var noteToDelete: Note?
    private var showDeleteAlert: Binding<Bool> {
        Binding(
            get: { noteToDelete != nil },
            set: { value in
                if !value {
                    noteToDelete = nil
                }
            }
        )
    }

    init(viewModel: TrashViewModel, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor<Note>(makeFetchRequest: viewModel.makeFetchRequestFactory(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

    var body: some View {
        ListView<TrashListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            header: "Notes are available for 30 days. After that time, they will be permanently deleted.",
            headerItems: [],
            footersItems: [],
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: { note in
                noteToDelete = note
            },
            viewContext: viewModel.viewContext
        )
        .environment(
            \.emptyListOverlayContent,
             EmptyListOverlayContent(
                title: "No notes in trash",
                description: "Deleted notes will appear here.",
                systemImage: "trash"
             )
        )
        .alert(error: $viewModel.error) {}
        .navigationTitle("Trash", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .notesSearchable(config: SearchTrashNotesConfig(), contextProvider: viewModel.contextProvider, onNoteTap: viewModel.tap)
        .onAppear(perform: viewModel.trackSeenEvent)
        .alert("Remove \"\(noteToDelete?.title, default: "")\"?", isPresented: showDeleteAlert, presenting: noteToDelete) { note in
            Button("Delete", role: .destructive) {
                viewModel.delete(note)
            }
            Button("Cancel", role: .cancel, action: {})
        } message: { _ in
            Text("Once deleted, this note cannot be restored.")
        }
    }
}
