import CoreData

final class TrashViewModel: BaseViewModel, ListViewModel {
    let headers: [ListViewHeader] = []
    let title: String = "Trash"
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }
    var swipeAction: ListViewSwipeAction<Note> {
        .action(title: "recover", systemImage: "arrow.up.trash", action: recover)
    }
    private let coordinator: TrashViewCoordinator
    private let contextProvider: ContextProvider

    init(coordinator: TrashViewCoordinator, contextProvider: ContextProvider) {
        self.contextProvider = contextProvider
        self.coordinator = coordinator
        super.init()
    }

    func tap(_ note: Note) {
        coordinator.show(note)
    }

    private func recover(note: Note) {
        run { () throws(JournalError) in
            note.recoverUserDeletion()
            try viewContext.journal.saveIfNeeded()
        }
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            viewContext.delete(note)
            try viewContext.journal.saveIfNeeded()
        }
    }

    func makeFetchRequest() -> NSFetchRequest<Note> {
        Note.makeBaseFetchRequest(format: "\(Constants.DuplicatableFieldNames.deduplicated) == nil AND \(#keyPath(Note.deletedByUser)) != nil")
    }
}
