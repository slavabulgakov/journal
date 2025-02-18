import CoreData

final class TrashViewModel: BaseViewModel, ListViewModel {
    let header: ListViewHeader? = nil
    let title: String = "Trash"
    var context: NSManagedObjectContext
    var swipeAction: ListViewSwipeAction<Note>? {
        .init(title: "recover", systemImage: "arrow.up.trash", action: recover)
    }
    private let coordinator: TrashViewCoordinator

    init(_ context: NSManagedObjectContext, coordinator: TrashViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        super.init()
    }

    func tap(_ note: Note) {
        coordinator.show(note)
    }

    private func recover(note: Note) {
        run { () throws(JournalError) in
            note.recoverUserDeletion()
            try context.journal.saveIfNeeded()
        }
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            context.delete(note)
            try context.journal.saveIfNeeded()
        }
    }

    func makeFetchRequest() -> NSFetchRequest<Note> {
        Note.makeBaseFetchRequest(format: "\(Constants.deduplicatedFieldName) == nil AND \(Constants.deletedByUserFieldName) != nil")
    }
}
