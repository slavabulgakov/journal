import CoreData
import Combine

final class UnderlyingNotesListViewModel: BaseViewModel, EntityListener, ListViewModel {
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
    var title: String { content.description }
    var entity: Folder? { content.folder }
    var swipeAction: ListViewSwipeAction<Note>
    private let onTap: (Note) -> Void
    private var cancellables = [AnyCancellable]()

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
        entityListenersManager.add(listener: self).store(in: &cancellables)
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
            try viewContext.journal.saveIfNeeded()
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
