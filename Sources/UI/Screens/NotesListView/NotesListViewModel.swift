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
    @Published var hasMoreNotes: Bool
    var fetchRequest: NSFetchRequest<Note> {
        let request = strategy.fetchRequest
        request.includesPropertyValues = false
        request.fetchLimit = fetchLimit
        return request
    }
    var shouldShowLoadingCell: Bool {
        fetchLimit > 0 && hasMoreNotes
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
        hasMoreNotes = Self.validateNotesCount(context, countRequest: strategy.fetchRequest)
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
    }

    private static func validateNotesCount(_ context: NSManagedObjectContext, countRequest: NSFetchRequest<Note>) -> Bool {
        countRequest.fetchLimit = Self.fetchLimit + 1
        let count = try! context.count(for: countRequest)
        return count > fetchLimit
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
                if fetchLimit > 0 {
                    hasMoreNotes = Self.validateNotesCount(context, countRequest: strategy.fetchRequest)
                }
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
