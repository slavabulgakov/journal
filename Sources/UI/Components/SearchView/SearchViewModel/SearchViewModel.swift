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
            guard let self, !searchText.isEmpty else { return }
//            self.request.predicate = NSPredicate(format: "%K CONTAINS[c] %@", #keyPath(Note.content), searchText)
            let key = #keyPath(Note.tokens) + "." + #keyPath(Token.word)
            self.request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                Note.defaultPredicate!,
                NSPredicate(format: "ANY %K BEGINSWITH %@", key, searchText.localizedLowercase)
            ])
            self.request.includesPropertyValues = false
            self.request.fetchLimit = 1000
            self.request.sortDescriptors = []
            self.fetch()
        }
    }

    private static func makeItems(
        notes: [Note],
        folder: Folder?,
        coordinator: SearchViewCoordinator,
        searchTextSource: SearchTextSource
    ) -> (currentFolderNotes: [SearchListItem], otherFolderNotes: [SearchListItem]) {
        notes.reduce(([SearchListItem](), [SearchListItem]())) { partialResult, note in
            let item = SearchListItem(note, searchText: searchTextSource.searchText, coordinator: coordinator)
            if let folder, folder.id == note.folder?.id {
                return (partialResult.0 + [item], partialResult.1)
            } else {
                return (partialResult.0, partialResult.1 + [item])
            }
        }
    }

    private static func makeSections(
        folder: Folder?,
        currentFolderNotes: [SearchListItem],
        otherFolderNotes: [SearchListItem]
    ) -> [SearchListSection] {
        var sections = [SearchListSection]()
        var allOtherSectionTitle = "Notes from all folders"
        if let folder {
            allOtherSectionTitle = "Notes from all other folders"
            let title = "Notes from \(folder.title) folder - \(currentFolderNotes.count) found"
            sections.append(SearchListSection(id: 0, title: title, items: currentFolderNotes))
        }
        let title = allOtherSectionTitle + " - \(otherFolderNotes.count) found"
        sections.append(SearchListSection(id: 1, title: title, items: otherFolderNotes))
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
        var foundFragment: AttributedString?
        if let searchText {
            let components = note.content.components(separatedBy: "\n")
            foundFragment = components.first(where: { text in
                text.range(of: searchText, options: .caseInsensitive) != nil
            })?.trim(around: searchText).bold(fragment: searchText)
        }

        self.init(
            id: note.id,
            title: note.title,
            folderName: note.folder?.title,
            foundFragment: foundFragment,
            tap: { coordinator.showNote(note) }
        )
    }
}

private extension String {
    func trim(around text: String) -> String {
        guard let range = self.range(of: text, options: .caseInsensitive) else { return "" }
        var prefix = ""
        var suffix = ""
        var startIndex = self.startIndex
        var endIndex = self.endIndex
        if let index = self.index(range.lowerBound, offsetBy: -3, limitedBy: self.startIndex) {
            prefix = "..."
            startIndex = index
        }
        if let index = self.index(range.upperBound, offsetBy: 100, limitedBy: self.endIndex) {
            suffix = "..."
            endIndex = index
        }
        return prefix + self[startIndex ..< endIndex].trimmingCharacters(in: [" "]) + suffix
    }

    func bold(fragment: String) -> AttributedString {
        var result = AttributedString(self)
        if let range = result.range(of: fragment, options: .caseInsensitive) {
            result[range].font = .system(size: 16, weight: .bold)
        }
        return result
    }
}
