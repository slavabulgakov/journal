import CoreData
import UIKit

@MainActor
final class SearchNotesModifierModel<Config: SearchNotesConfig>: ObservableObject {
    private let searchTextSource: SearchTextSource
    private var searchTask: Task<Void, Never>?
    private let isAllNotesFolder: Bool
    @Published var notes = [Note]()
    @Published var isSearching = false
    @Published var error: JournalError?
    let headerText: String
    var isEmpty: Bool { notes.isEmpty }
    @Published var searchText: String = "" {
        didSet {
            guard oldValue != searchText else { return }
            searchTextSource.searchText = searchText
        }
    }

    init(config: Config, contextProvider: ContextProvider) {
        self.searchTextSource = SearchTextSource()
        headerText = config.header
        isAllNotesFolder = config.isAllNotesFolder

        let stream = AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            searchTextSource.onChange = { text in
                continuation.yield(text)
            }
        }
        searchTask = Task { [weak self] in
            let backgroundContext = contextProvider.makeNewBackgroundContext()
            for await text in stream where !text.isEmpty {
                self?.isSearching = true
                do throws(JournalError) {
                    let ids = try await backgroundContext.journal.perform { @Sendable () throws(JournalError) -> [NSManagedObjectID] in
                        let fetchRequest = config.makeFetchRequest(text: text)
                        let notes = try JournalError.wrap(fetchRequest.execute())
                        return notes.map(\.objectID)
                    }
                    defer { self?.isSearching = false }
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
                    self?.error = error
                    self?.isSearching = false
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
            .highlight(fragment: searchText)
        return result ?? AttributedString()
    }

    func folderTitle(for note: Note) -> String? {
        guard isAllNotesFolder else { return nil }
        return note.folder?.title ?? String(localized: "Notes") 
    }

    deinit {
        searchTask?.cancel()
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

    func highlight(fragment: String) -> AttributedString {
        var result = AttributedString(self, attributes: AttributeContainer([.font: UIFont.preferredFont(forTextStyle: .subheadline), .foregroundColor: UIColor.secondaryLabel]))
        if let range = result.range(of: fragment, options: .caseInsensitive) {
            result[range].foregroundColor = .label
        }
        return result
    }
}
