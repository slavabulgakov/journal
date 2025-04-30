import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener, ListViewModel {
    let viewContext: NSManagedObjectContext
    let header: ListViewHeader? = nil
    let swipeAction: ListViewSwipeAction<Note>? = nil
    @Published var folder: Folder?
    var title: String { folder?.title ?? "All notes" }
    var entity: Folder? { folder }
    private let coordinator: NotesListViewCoordinatorProtocol
    private let strategy: NotesListViewStrategy
    private var cancellables = [AnyCancellable]()

    init(
        coordinator: NotesListViewCoordinatorProtocol,
        strategy: NotesListViewStrategy,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider
    ) {
        viewContext = contextProvider.viewContext
        folder = strategy.folder
        self.coordinator = coordinator
        self.strategy = strategy
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
    }

    func add() {
        coordinator.addNewNote(to: folder, onFinish: strategy.onNewNoteAdded)
    }

    func cancel() {
        coordinator.dismiss()
    }

    func updated(_ folder: Folder) {
        self.folder = folder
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
        strategy.tap(note)
    }

    func makeFetchRequest() -> NSFetchRequest<Note> {
        strategy.fetchRequest
    }
}
