import CoreData

final class SearchViewModel: BaseViewModel {
    @Published var sections = [SearchListSection]()
    private let dataSource: DataSource<Note>
    private let request = Note.makeDefaultFetchRequest()

    init(_ context: NSManagedObjectContext, coordinator: SearchViewCoordinator, searchTextSource: SearchTextSource, folder: Folder?) {
        dataSource = DataSource(context, fetchRequest: request)
        super.init()
        dataSource.$items.map { notes in
            let items = Self.makeItems(notes: notes, folder: folder, coordinator: coordinator, searchTextSource: searchTextSource)
            return Self.makeSections(folder: folder, currentFolderNotes: items.currentFolderNotes, otherFolderNotes: items.otherFolderNotes)
        }.assign(to: &$sections)
        searchTextSource.onChange = { [weak self] searchText in
            guard let self else { return }
            self.request.predicate = NSPredicate(format: "%K CONTAINS %@", #keyPath(Note.content), searchText)
            self.fetch()
        }
    }

    private static func makeItems(notes: [Note], folder: Folder?, coordinator: SearchViewCoordinator, searchTextSource: SearchTextSource) -> (currentFolderNotes: [SearchListItem], otherFolderNotes: [SearchListItem]) {
        notes.reduce(([SearchListItem](), [SearchListItem]())) { partialResult, note in
            let item = SearchListItem(note, searchText: searchTextSource.searchText, coordinator: coordinator)
            if let folder, folder.id == note.folder?.id {
                return (partialResult.0 + [item], partialResult.1)
            } else {
                return (partialResult.0, partialResult.1 + [item])
            }
        }
    }

    private static func makeSections(folder: Folder?, currentFolderNotes: [SearchListItem], otherFolderNotes: [SearchListItem]) -> [SearchListSection] {
        var sections = [SearchListSection]()
        var allOtherSectionTitle = "Notes from all folders"
        if let folder {
            allOtherSectionTitle = "Notes from all other folders"
            sections.append(SearchListSection(id: 0, title: "Notes from \(folder.title) folder", items: currentFolderNotes))
        }
        sections.append(SearchListSection(id: 1, title: allOtherSectionTitle, items: otherFolderNotes))
        return sections
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }
}

@MainActor
private extension SearchViewModel.SearchListItem {
    init(_ note: Note, searchText: String?, coordinator: SearchViewCoordinator) {
        let components = note.content.components(separatedBy: "\n")
        let foundFragment = components.first(where: { text in
            guard let searchText else { return false }
            return text.range(of: searchText, options: .caseInsensitive) != nil
        })
        self.init(
            id: note.id,
            title: note.title,
            folderName: note.folder?.title,
            foundFragment: foundFragment,
            tap: { coordinator.showNote(note) }
        )
    }
}
