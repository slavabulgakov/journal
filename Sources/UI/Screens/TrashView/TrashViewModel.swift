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
        analytics.track(JournalAnalyticsEvent.screenOpened(.trash))
    }

    func tap(_ note: Note) {
        coordinator.show(note)
    }

    private func recover(note: Note) {
        run { () throws(JournalError) in
            note.recoverUserDeletion()
            try viewContext.journal.save()
            analytics.track(JournalAnalyticsEvent.noteRecoveredFromTrash)
        }
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            viewContext.delete(note)
            try viewContext.journal.save()
            analytics.track(JournalAnalyticsEvent.notePermanentlyDeleted)
        }
    }

    nonisolated func makeFetchRequest() -> NSFetchRequest<Note> {
        Note.makeBaseFetchRequest(format: "\(Constants.DuplicatableFieldNames.deduplicated) == nil AND \(#keyPath(Note.deletedByUser)) != nil")
    }

    func makeFetchRequestFactory() -> (@Sendable (NSManagedObjectContext) -> NSFetchRequest<Note>) {
        { [makeFetchRequest] _ in
            makeFetchRequest()
        }
    }
}
