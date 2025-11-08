import CoreData
import UIKit

@MainActor
final class SearchViewModel<Factory: SearchNotesFetchRequestFactory> {
    private let searchTextSource: SearchTextSource
    private let coordinator: SearchViewCoordinator
    private var searchTask: Task<Void, Never>?
    private var notes = [Note]()
    weak var delegate: SearchViewModelDelegate?
    var notesCount: Int { notes.count }
    let headerText: String

    init(searchTextSource: SearchTextSource, coordinator: SearchViewCoordinator, factory: Factory, contextProvider: ContextProvider) {
        self.searchTextSource = searchTextSource
        self.coordinator = coordinator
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

    func selectNote(at index: Int) {
        coordinator.select(notes[index])
    }

    func title(at index: Int) -> String {
        notes[index].title
    }

    func subtitle(at index: Int) -> NSAttributedString {
        let note = notes[index]
        let searchText = searchTextSource.searchText
        let components = note.content.components(separatedBy: "\n")
        let result = components.first(where: { text in
            text.range(of: searchText, options: .caseInsensitive) != nil
        })?.trim(around: searchText).bold(fragment: searchText)
        return result ?? NSAttributedString()
    }

    deinit {
        searchTask?.cancel()
    }
}

@MainActor
protocol SearchViewModelDelegate: AnyObject {
    func searchViewModelDidStartSearching()
    func searchViewModelDidFinishSearching()
    func searchViewModelDidFinishSearching(with error: JournalError)
}

extension String {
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

    func bold(fragment: String) -> NSAttributedString {
        let fontSize = CGFloat(12)
        let result = NSMutableAttributedString(string: self, attributes: [.font: UIFont.systemFont(ofSize: fontSize)])
        let range = NSString(string: self).range(of: fragment, options: .caseInsensitive)
        result.addAttribute(.font, value: UIFont.systemFont(ofSize: fontSize, weight: .bold), range: range)
        return result
    }

    func bold2(fragment: String) -> AttributedString {
        let fontSize = CGFloat(12)
        var result = AttributedString(self, attributes: AttributeContainer([.font: UIFont.systemFont(ofSize: fontSize)]))
        if let range = result.range(of: fragment, options: .caseInsensitive) {
            result[range].font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        }
        return result
    }
}
