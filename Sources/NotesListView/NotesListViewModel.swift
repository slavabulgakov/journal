import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel, EntityListener {
    @Published var items = [NoteListItem]()
    @Published var folder: Folder?
    var title: String { folder?.title ?? "All notes" }
    var entity: Folder? { folder }
    private let context: NSManagedObjectContext
    private let dataSource: DataSource<Note>
    private let coordinator: NotesListViewCoordinator
    private let strategy: NotesListViewStrategy
    private var shouldCreateNewNote: Bool
    private var cancellables = [AnyCancellable]()

    @MainActor
    init(coreData: CoreData, coordinator: NotesListViewCoordinator, strategy: NotesListViewStrategy) {
        context = coreData.viewContext
        folder = strategy.folder
        self.coordinator = coordinator
        shouldCreateNewNote = strategy.shouldCreateNewNote
        dataSource = DataSource(coreData.viewContext, fetchRequest: strategy.fetchRequest)
        self.strategy = strategy
        super.init()
        dataSource.mapPublishedItems({ entity in
            NoteListItem(
                id: entity.id,
                title: entity.title,
                tap: { strategy.tap(entity) },
                delete: { [weak self] in self?.delete(note: entity) }
            )
        }).assign(to: &$items)
        coreData.add(listener: self).store(in: &cancellables)
    }

    @MainActor
    func add() {
        coordinator.addNewNote(to: folder).sink(receiveValue: strategy.onNewNoteAdded).store(in: &cancellables)
    }

    @MainActor 
    func fetch() {
        log()
        run {
            try dataSource.fetch()
        }
        if shouldCreateNewNote {
            shouldCreateNewNote = false
            add()
        }
    }

    func updated(_ template: Folder) {
        self.folder = folder
    }

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    @MainActor
    func delete(note: Note) {
        run {
            note.markAsDeletedByUser()
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }
}
