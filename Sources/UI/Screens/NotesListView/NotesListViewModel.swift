import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener {
    static let fetchLimit = 1000
    @Published var folder: Folder?
    @Published var fetchLimit: Int
    var title: String { folder?.title ?? "All notes" }
    var entity: Folder? { folder }
    let context: NSManagedObjectContext
    @Published var hasNotesFetchLimitReached = false
    var fetchRequest: NSFetchRequest<Note> {
        let request = strategy.fetchRequest
        request.includesPropertyValues = false
        request.fetchLimit = fetchLimit
        return request
    }
    var shouldShowLoadingCell: Bool {
        fetchLimit > 0 && hasNotesFetchLimitReached
    }
    private let coordinator: NotesListViewCoordinator
    private let strategy: NotesListViewStrategy
    private var shouldCreateNewNote: Bool
    private var cancellables = [AnyCancellable]()

    init(_ coreData: CoreData, coordinator: NotesListViewCoordinator, strategy: NotesListViewStrategy) {
        context = coreData.viewContext
        folder = strategy.folder
        self.coordinator = coordinator
        shouldCreateNewNote = strategy.shouldCreateNewNote
        self.strategy = strategy
        fetchLimit = Self.fetchLimit
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
    }

    func updateNotesCount(_ count: Int) {
        hasNotesFetchLimitReached = count >= fetchLimit
    }

    func add() {
        coordinator.addNewNote(to: folder, onFinish: strategy.onNewNoteAdded)
    }

    func updated(_ folder: Folder) {
        self.folder = folder
    }

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func delete(note: Note) {
        run {
            note.markAsDeletedByUser()
            if context.hasChanges {
                try context.save()
            }
        }
    }

    func tap(_ note: Note) {
        strategy.tap(note)
    }

    func loadAll() {
        fetchLimit = 0
    }
}
