import CoreData

@MainActor
final class SearchNotesModifierModel<Factory: SearchNotesFetchRequestFactory>: ObservableObject {
    private let searchTextSource: SearchTextSource
    private var searchTask: Task<Void, Never>?
    @Published var notes = [Note]()
    weak var delegate: SearchViewModelDelegate?
    var notesCount: Int { notes.count }
    let headerText: String
    @Published var searchText: String = "" {
        didSet {
            guard oldValue != searchText else { return }
            searchTextSource.searchText = searchText
        }
    }

    init(factory: Factory, contextProvider: ContextProvider) {
        self.searchTextSource = SearchTextSource()
        headerText = factory.text

        let stream = AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            searchTextSource.onChange = { text in
                continuation.yield(text)
            }
        }
        searchTask = Task { [weak self] in
            let backgroundContext = contextProvider.makeNewBackgroundContext()
            for await text in stream where !text.isEmpty {
                self?.delegate?.searchViewModelDidStartSearching()
                do throws(JournalError) {
                    let ids = try await backgroundContext.journal.perform { @Sendable () throws(JournalError) -> [NSManagedObjectID] in
                        let fetchRequest = factory.makeFetchRequest(text: text)
                        let notes = try JournalError.wrap(fetchRequest.execute())
                        return notes.map(\.objectID)
                    }
                    defer { self?.delegate?.searchViewModelDidFinishSearching() }
                    guard !Task.isCancelled else {
                        return
                    }
                    var notes = [Note]()
                    for id in ids {
                        let note = contextProvider.viewContext.object(with: id) as? Note
                        try notes.append(note.unwrap())
                    }
                    self?.notes = notes
                } catch {
                    log(error)
                    self?.delegate?.searchViewModelDidFinishSearching(with: error)
                }
            }
        }
    }

    func subtitle(for note: Note) -> AttributedString {
        let searchText = searchTextSource.searchText
        let components = note.content.components(separatedBy: "\n")
        let result = components
            .first(where: { text in
                text.range(of: searchText, options: .caseInsensitive) != nil
            })?
            .trim(around: searchText)
            .bold2(fragment: searchText)
        return result ?? AttributedString()
    }

    deinit {
        searchTask?.cancel()
    }
}
