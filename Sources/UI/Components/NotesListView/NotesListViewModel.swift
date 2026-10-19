import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener {
    enum Content {
        case folder(EntityID<Folder>)
        case allNotes
        case notes

        var folder: EntityID<Folder>? {
            switch self {
            case .folder(let folder): folder
            case .allNotes, .notes: nil
            }
        }
    }
    let viewContext: NSManagedObjectContext
    @Published var content: Content
    var title: String = ""
    var entity: Folder?
    var swipeAction: ListViewSwipeAction<Note>
    var isAllNotesFolder: Bool {
        switch content {
        case .allNotes: true
        case .folder, .notes: false
        }
    }
    private let onTap: (Note) -> Void
    private var cancellable: AnyCancellable?
    private let analytics: AnalyticsManagerProtocol

    init(
        content: Content,
        swipeAction: ListViewSwipeAction<Note>,
        onTap: @escaping (Note) -> Void,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider,
        analytics: AnalyticsManagerProtocol
    ) {
        viewContext = contextProvider.viewContext
        self.analytics = analytics
        self.content = content
        self.swipeAction = swipeAction
        self.onTap = onTap
        super.init()
        cancellable = entityListenersManager.add(listener: self)
        update(content: content)
    }

    private func update(content: Content) {
        switch content {
        case .folder(let folder):
            let folder = folder.object(from: viewContext)
            title = folder.title
            entity = folder
        case .allNotes:
            title = String(localized: "All Notes")
            entity = nil
        case .notes:
            title = String(localized: "Notes")
            entity = nil
        }
    }

    func updated(_ folder: Folder) {
        content = .folder(.init(folder))
        update(content: content)
    }

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            note.markAsMovedToTrash()
            try viewContext.journal.save()
            analytics.track(NoteTracking.Event.movedToTrash)
        }
    }

    func tap(_ note: Note) {
        onTap(note)
    }

    func makeFetchRequest() -> NSFetchRequest<Note> {
        let factory = makeFetchRequestFactory()
        return factory(viewContext)
    }

    func makeFetchRequestFactory() -> @Sendable (NSManagedObjectContext) -> NSFetchRequest<Note> {
        { [content] _ in
            switch content {
            case .allNotes:
                Note.makeNonTrashFetchRequest()
            case .notes:
                Note.makeNonTrashFetchRequest([NSPredicate(format: "%K == nil", #keyPath(Note.folder))])
            case .folder(let folder):
                Note.makeNonTrashFetchRequest([NSPredicate(format: "%K == %@", #keyPath(Note.folder), folder.id)])
            }
        }
    }
}
