import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel, EntityListener {
    var context: NSManagedObjectContext { coreData.viewContext }
    var items: [NoteListItem] { dataSource.items }
    @Published var dataSource: DataSource<Note, NoteListItem>
    @Published var folder: Folder
    var title: String { folder.title }
    var entity: Folder? { folder }
    private let coordinator: NotesListViewCoordinator
    private let coreData: CoreData
    private var shouldCreateNewNote: Bool
    private var cancellables = [AnyCancellable]()

    @MainActor
    init(coreData: CoreData, folder: Folder, shouldCreateNewNote: Bool, coordinator: NotesListViewCoordinator) {
        self.coreData = coreData
        self.folder = folder
        self.coordinator = coordinator
        self.shouldCreateNewNote = shouldCreateNewNote
        let fetchRequest = Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
        dataSource = DataSource(context: coreData.viewContext, fetchRequest: fetchRequest, map: NoteListItem.init)
        super.init()
        dataSource.objectWillChange.sink(receiveValue: { [objectWillChange] _ in
            objectWillChange.send()
        }).store(in: &cancellables)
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

    func tap(item: NoteListItem) {
        coordinator.show(item.entity)
    }

    func edit(item: NoteListItem) {
    }

    func updated(_ template: Folder) {
        self.folder = folder
    }

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    @MainActor
    func delete(item: NoteListItem) {
        run {
            item.entity.markAsDeletedByUser()
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }
}
