import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    var items: [NoteListItem] { dataSource.items }
    @Published var dataSource: DataSource<NoteEntity, NoteListItem>
    var show: ((NoteListItem?) -> Void)
    var title: String = "NotesListViewModel"
    private let templateListItem: TemplateListItem
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, templateListItem: TemplateListItem, show: @escaping ((NoteListItem?) -> Void)) {
        self.context = context
        self.templateListItem = templateListItem
        self.show = show
        let fetchRequest = NoteEntity.sortedFetchRequest
        fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(NoteEntity.template), templateListItem.entity)
        dataSource = DataSource(context: context, fetchRequest: fetchRequest, map: NoteListItem.init)
        super.init()
        cancellable = dataSource.objectWillChange.sink { _ in
            self.objectWillChange.send()
        }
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
}
