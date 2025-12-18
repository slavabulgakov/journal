import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener {
    enum Content: CustomStringConvertible {
        case folder(Folder)
        case allNotes
        case notes

        var description: String {
            switch self {
            case .folder(let folder): folder.title
            case .allNotes: "All notes"
            case .notes: "Notes"
            }
        }

        var folder: Folder? {
            switch self {
            case .folder(let folder): folder
            case .allNotes, .notes: nil
            }
        }
    }
    let viewContext: NSManagedObjectContext
    let headers: [ListViewHeader] = []
    @Published var content: Content
    @Published var title: String
    var entity: Folder? { content.folder }
    var swipeAction: ListViewSwipeAction<Note>
    private let onTap: (Note) -> Void
    private var cancellables: [AnyCancellable] = []
    private var syncMonitor: SyncMonitor

    init(
        content: Content,
        swipeAction: ListViewSwipeAction<Note>,
        onTap: @escaping (Note) -> Void,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider,
        syncMonitor: SyncMonitor
    ) {
        viewContext = contextProvider.viewContext
        self.content = content
        self.swipeAction = swipeAction
        self.onTap = onTap
        self.syncMonitor = syncMonitor
        title = content.description
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
        syncMonitor.$isInProgress.sink { [weak self] isInProgress in
            self?.title = content.description + (isInProgress ? " (Syncing...)" : "")
        }.store(in: &cancellables)
    }

    func updated(_ folder: Folder) {
        content = .folder(folder)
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
        switch content {
        case .allNotes:
            Note.makeDefaultFetchRequest()
        case .notes:
            Note.makeDefaultFetchRequest(format: "%K == nil", args: #keyPath(Note.folder))
        case .folder(let folder):
            Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
        }
    }
}
