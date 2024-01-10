import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel, EntityListener {
    var context: NSManagedObjectContext { coreData.viewContext }
    var items: [NoteListItem] { dataSource.items }
    @Published var dataSource: DataSource<NoteEntity, NoteListItem>
    @Published var template: TemplateEntity
    var title: String { template.title }
    private let show: ((NoteEntity) -> Void)
    private let addNewNote: (() -> AnyPublisher<NoteEntity, Never>)
    private let back: () -> Void
    private let coreData: CoreData
    private var shouldCreateNewNote: Bool
    private var cancellables = [AnyCancellable]()

    init(coreData: CoreData, template: TemplateEntity, shouldCreateNewNote: Bool, show: @escaping ((NoteEntity) -> Void), addNewNote: @escaping () -> AnyPublisher<NoteEntity, Never>, back: @escaping () -> Void) {
        self.coreData = coreData
        self.template = template
        self.show = show
        self.addNewNote = addNewNote
        self.back = back
        self.shouldCreateNewNote = shouldCreateNewNote
        let fetchRequest = NoteEntity.sortedFetchRequest
        fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(NoteEntity.template), template)
        dataSource = DataSource(context: coreData.viewContext, fetchRequest: fetchRequest, map: NoteListItem.init)
        super.init()
        dataSource.objectWillChange.sink(receiveValue: { [objectWillChange] _ in
            objectWillChange.send()
        }).store(in: &cancellables)
        coreData.add(listener: self).store(in: &cancellables)
    }

    func add() {
        addNewNote().sink(receiveValue: { [weak self] note in
            self?.show(note)
        }).store(in: &cancellables)
    }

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
        show(item.entity)
    }

    func edit(item: NoteListItem) {
    }

    func updated(_ template: TemplateEntity) {
        guard template.objectID == self.template.objectID else { return }
        self.template = template
    }

    func deleted(_ entity: TemplateEntity) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
