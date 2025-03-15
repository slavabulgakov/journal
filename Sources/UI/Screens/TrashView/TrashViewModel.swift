import CoreData

final class TrashViewModel: BaseViewModel, ListViewModel {
    let header: ListViewHeader? = nil
    let title: String = "Trash"
    var viewContext: NSManagedObjectContext
    var swipeAction: ListViewSwipeAction<Note>? {
        .init(title: "recover", systemImage: "arrow.up.trash", action: recover)
    }
    private let coordinator: TrashViewCoordinator

    init(_ viewContext: NSManagedObjectContext, coordinator: TrashViewCoordinator) {
        self.viewContext = viewContext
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
        Note.makeBaseFetchRequest(format: "\(Constants.deduplicatedFieldName) == nil AND \(Constants.deletedByUserFieldName) != nil")
    }
}
