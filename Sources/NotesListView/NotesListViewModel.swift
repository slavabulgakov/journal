import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel, ConcreteListener {
    var context: NSManagedObjectContext { coreData.viewContext }
    var items: [NoteListItem] { dataSource.items }
    @Published var dataSource: DataSource<NoteEntity, NoteListItem>
    @Published var entity: TemplateEntity
    var title: String { entity.title }
    private let show: ((NoteListItem?) -> Void)
    private let back: () -> Void
    private let coreData: CoreData
    private var cancellables = [AnyCancellable]()

    init(coreData: CoreData, entity: TemplateEntity, show: @escaping ((NoteListItem?) -> Void), back: @escaping () -> Void) {
        self.coreData = coreData
        self.entity = entity
        self.show = show
        self.back = back
        let fetchRequest = NoteEntity.sortedFetchRequest
        fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(NoteEntity.template), entity)
        dataSource = DataSource(context: coreData.viewContext, fetchRequest: fetchRequest, map: NoteListItem.init)
        super.init()
        dataSource.objectWillChange.sink(receiveValue: { _ in
            self.objectWillChange.send()
        }).store(in: &cancellables)
        coreData.add(listener: self).store(in: &cancellables)
    }

    func add() {
        show(nil)
    }

    func fetch() {
        log()
        run {
            try dataSource.fetch()
        }
    }

    func tap(item: NoteListItem) {
        show(item)
    }

    func edit(item: NoteListItem) {
    }

    func updated(_ entity: TemplateEntity) {
        DispatchQueue.main.async {
            self.entity = entity
        }
    }

    func deleted(_ entity: TemplateEntity) {
        DispatchQueue.main.async {
            self.alert = Alert(title: "This template \"\(entity.title)\" was deleted.", okay: { [weak self] in self?.back() })
        }
    }
}
