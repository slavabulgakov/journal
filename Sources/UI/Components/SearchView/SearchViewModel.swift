import CoreData
import Combine

final class SearchViewModel: BaseViewModel {
    @Published var items = [SearchListItem]()
    private let dataSource: DataSource<Note>
    private let request = Note.makeDefaultFetchRequest()
    private var cancellable: AnyCancellable?

    init(_ context: NSManagedObjectContext, coordinator: SearchViewCoordinator, searchTextSource: SearchTextSource, folder: Folder?) {
        dataSource = DataSource(context, fetchRequest: request)
        super.init()
        dataSource.mapPublishedItems { [searchTextSource] note in
            SearchListItem(
                note,
                searchText: searchTextSource.searchText,
                tap: { coordinator.showNote(note) }
            )
        }.assign(to: &$items)
        cancellable = searchTextSource.searchTextPublisher.sink { [weak self] searchText in
            var predicates = [NSPredicate(format: "%K CONTAINS %@", #keyPath(Note.content), searchText ?? "")]
            if let folder {
                predicates.append(NSPredicate(format: "%K == %@", #keyPath(Note.folder.id), folder.id as CVarArg))
            }
            self?.request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
            self?.fetch()
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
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
