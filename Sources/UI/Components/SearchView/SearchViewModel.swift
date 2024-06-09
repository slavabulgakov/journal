import CoreData

final class SearchViewModel: BaseViewModel {
    @Published var items = [SearchListItem]()
    private let dataSource: DataSource<Note>
    private let request = NSFetchRequest<Note>(entityName: "Note")
    private var searchText: String?

    init(_ context: NSManagedObjectContext, coordinator: SearchViewCoordinator) {
        request.sortDescriptors = []
        dataSource = DataSource(context, fetchRequest: request)
        super.init()
        dataSource.mapPublishedItems { [weak self] note in
            SearchListItem(
                note,
                searchText: self?.searchText,
                tap: { coordinator.showNote(note) }
            )
        }.assign(to: &$items)
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    func fetch(_ searchText: String) {
        self.searchText = searchText
        request.predicate = NSPredicate(format: "%K CONTAINS %@", #keyPath(Note.content), searchText)
        fetch()
    }
}

private extension SearchViewModel.SearchListItem {
    convenience init(_ note: Note, searchText: String?, tap: @escaping () -> Void) {
        let components = note.content.components(separatedBy: "\n")
        let foundFragment = components.first(where: { text in
            guard let searchText else { return false }
            return text.range(of: searchText, options: .caseInsensitive) != nil
        })
        self.init(
            title: note.title,
            folderName: note.folder?.title,
            foundFragment: foundFragment,
            tap: tap
        )
    }
}
