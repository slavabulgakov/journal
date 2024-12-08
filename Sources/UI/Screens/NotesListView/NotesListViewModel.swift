import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener, NewListViewModel {
    let context: NSManagedObjectContext
    let header: NewListViewHeader? = nil
    @Published var folder: Folder?
    @Published var fetchLimit = 1000
    @Published var hasFetchLimitReached = false
    var title: String { folder?.title ?? "All notes" }
    var entity: Folder? { folder }
    var fetchRequest: NSFetchRequest<Note> {
        let request = strategy.fetchRequest
        request.includesPropertyValues = false
        request.fetchLimit = fetchLimit
        return request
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
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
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

    func delete(_ note: Note) {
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
}
