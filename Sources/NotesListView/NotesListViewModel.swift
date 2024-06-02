import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel, EntityListener {
    @Published var items = [NoteListItem]()
    @Published var folder: Folder?
    var title: String { folder?.title ?? "" }
    var entity: Folder? { folder }
    private let context: NSManagedObjectContext
    private let dataSource: DataSource<Note>
    private let coordinator: NotesListViewCoordinator
    private var shouldCreateNewNote: Bool
    private var cancellables = [AnyCancellable]()

    @MainActor
    init(coreData: CoreData, folder: Folder?, shouldCreateNewNote: Bool, coordinator: NotesListViewCoordinator) {
        self.context = coreData.viewContext
        self.folder = folder
        self.coordinator = coordinator
        self.shouldCreateNewNote = shouldCreateNewNote
        let fetchRequest: NSFetchRequest<Note>
        if let folder {
            fetchRequest = Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
        } else {
            fetchRequest = Note.makeDefaultFetchRequest()
        }
        dataSource = DataSource(coreData.viewContext, fetchRequest: fetchRequest)
        super.init()
        dataSource.mapPublishedItems({ entity in
            NoteListItem(
                id: entity.id,
                title: entity.title,
                tap: { coordinator.show(entity) },
                delete: { [weak self] in self?.delete(note: entity) }
            )
        }).assign(to: &$items)
        coreData.add(listener: self).store(in: &cancellables)
    }

    @MainActor
    func add() {
        coordinator.addNewNote(folder).sink(receiveValue: { [weak coordinator] note in
            coordinator?.show(note)
        }).store(in: &cancellables)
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
