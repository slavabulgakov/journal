import CoreData

final class TrashViewModel: BaseViewModel {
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
            try viewContext.journal.save()
        }
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            viewContext.delete(note)
            try viewContext.journal.save()
        }
    }

    func makeFetchRequest() -> NSFetchRequest<Note> {
        Note.makeBaseFetchRequest(format: "\(Constants.DuplicatableFieldNames.deduplicated) == nil AND \(#keyPath(Note.deletedByUser)) != nil")
    }
}
