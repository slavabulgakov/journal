import CoreData

final class TrashViewModel: BaseViewModel {
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }
    var swipeAction: ListViewSwipeAction<Note> {
        .action(title: "recover", systemImage: "arrow.up.trash", action: recover)
    }
    private let coordinator: TrashViewCoordinator
    let contextProvider: ContextProvider
    private let analytics: AnalyticsManagerProtocol

    init(coordinator: TrashViewCoordinator, contextProvider: ContextProvider, analytics: AnalyticsManagerProtocol) {
        self.contextProvider = contextProvider
        self.coordinator = coordinator
        self.analytics = analytics
        super.init()
    }

    func trackSeenEvent() {
        analytics.track(TrashTracking.screen)
    }

    func tap(_ note: Note) {
        coordinator.show(note)
    }

    private func recover(note: Note) {
        run { () throws(JournalError) in
            note.recoverUserDeletion()
            try viewContext.journal.save()
            analytics.track(TrashTracking.Event.noteRecovered)
        }
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            note.delete(in: viewContext)
            try viewContext.journal.save()
            analytics.track(TrashTracking.Event.notePermanentlyDeleted)
        }
    }

    nonisolated func makeFetchRequest() -> NSFetchRequest<Note> {
        Note.makeBaseFetchRequest([
            NSPredicate(format: "\(#keyPath(Note.deduplicated)) == nil"),
            NSPredicate(format: "\(#keyPath(Note.permanentlyDeleted)) == nil"),
            NSPredicate(format: "\(#keyPath(Note.deletedByUser)) != nil"),
        ])
    }

    func makeFetchRequestFactory() -> (@Sendable (NSManagedObjectContext) -> NSFetchRequest<Note>) {
        { [makeFetchRequest] _ in
            makeFetchRequest()
        }
    }
}
