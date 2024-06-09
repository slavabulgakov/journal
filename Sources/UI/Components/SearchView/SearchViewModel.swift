import CoreData

final class SearchViewModel: BaseViewModel, ListViewModel {
    @Published var items = [SearchListItem]()
    private let dataSource: DataSource<Note>
    private let request = NSFetchRequest<Note>(entityName: "Note")

    init(_ context: NSManagedObjectContext) {
        request.sortDescriptors = []
        dataSource = DataSource(context, fetchRequest: request)
        super.init()
        dataSource.mapPublishedItems { note in
            SearchListItem(title: note.title, tap: {})
        }.assign(to: &$items)
    }

    func add() {
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    func fetch(_ text: String) {
        request.predicate = NSPredicate(format: "%K CONTAINS %@", #keyPath(Note.content), text)
        fetch()
    }
}
