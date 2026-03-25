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
    let headers: [ListViewHeader] = []
    @Published var content: Content
    var title: String = ""
    var entity: Folder?
    var swipeAction: ListViewSwipeAction<Note>
    private let onTap: (Note) -> Void
    private var cancellable: AnyCancellable?

    init(
        content: Content,
        swipeAction: ListViewSwipeAction<Note>,
        onTap: @escaping (Note) -> Void,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider
    ) {
        viewContext = contextProvider.viewContext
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
            title = "All notes"
            entity = nil
        case .notes:
            title = "Notes"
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
            note.markAsDeletedByUser()
            try viewContext.journal.save()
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
        let content = content
        return { context in
            switch content {
            case .allNotes:
                return Note.makeDefaultFetchRequest()
            case .notes:
                return Note.makeDefaultFetchRequest(format: "%K == nil", args: #keyPath(Note.folder))
            case .folder(let folder):
                let folder = folder.object(from: context)
                return Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
            }
        }
    }
}
