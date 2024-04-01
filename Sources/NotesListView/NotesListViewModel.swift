import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel, EntityListener {
    var context: NSManagedObjectContext { coreData.viewContext }
    var items: [NoteListItem] { dataSource.items }
    @Published var dataSource: DataSource<Note, NoteListItem>
    @Published var template: Template
    var title: String { template.title }
    var entity: Template? { template }
    private let coordinator: NotesListViewCoordinator
    private let coreData: CoreData
    private var shouldCreateNewNote: Bool
    private var cancellables = [AnyCancellable]()

    @MainActor
    init(coreData: CoreData, template: Template, shouldCreateNewNote: Bool, coordinator: NotesListViewCoordinator) {
        self.coreData = coreData
        self.template = template
        self.coordinator = coordinator
        self.shouldCreateNewNote = shouldCreateNewNote
        let fetchRequest = Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.template), template)
        dataSource = DataSource(context: coreData.viewContext, fetchRequest: fetchRequest, map: NoteListItem.init)
        super.init()
        dataSource.objectWillChange.sink(receiveValue: { [objectWillChange] _ in
            objectWillChange.send()
        }).store(in: &cancellables)
        coreData.add(listener: self).store(in: &cancellables)
    }

    @MainActor
    func add() {
        coordinator.addNewNote(template).sink(receiveValue: { [weak coordinator] note in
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

    func updated(_ template: Template) {
        guard template.objectID == self.template.objectID else { return }
        self.template = template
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
