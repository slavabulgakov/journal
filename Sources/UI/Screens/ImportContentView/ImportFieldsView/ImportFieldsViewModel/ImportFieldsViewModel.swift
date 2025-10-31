import Combine
import CoreData
import SwiftUI

@MainActor
final class ImportFieldsViewModel: BaseViewModel {
    @Published var pickedNote: PickedNote?
    @Published var fields = [ImportFieldViewModel]()
    @Published var openInApp = false
    @Published var webViewState: ImportFieldsWebViewState?
    @Published var needsCookieConsent: Bool = false
    @Published var isLinkResolving: Bool = false
    @Published var text: String = "" {
        didSet {
            run { () throws(JournalError) in
                try updateFields()
                resolveLinks()
            }
        }
    }
    @Published var selectedURL: URL? {
        didSet {
            if let url = selectedURL {
                showWebView(url)
            }
        }
    }
    private let externalContent: ExternalContent
    private let viewContext: NSManagedObjectContext
    private var resolvedLinks: [URL: URL] = [:] {
        didSet {
            run { () throws(JournalError) in
                try updateFields()
            }
        }
    }
    var saveButtonTitle: String { openInApp ? "Open in App" : "Save" }
    var notePickerButtonFooterText: String {
        let text = "The selected fields will be saved"
        switch pickedNote {
        case .note(let note):
            return "\(text) to the note \"\(note.title)\"."
        case .newNoteIn(let folder):
            return "\(text) in a new note in the folder \"\(folder.title)\"."
        case nil:
            return "\(text) in a new note."
        }
    }
    var notePickerButtonText: String {
        switch pickedNote {
        case .note(let note):
            note.title
        case .newNoteIn(let folder):
            "\(folder.title) — New note"
        case nil:
            "New note"
        }
    }
    private weak var coordinator: ImportFieldsViewCoordinatorProtocol?
    private var cancellable: AnyCancellable?
    private var attachmentFields = [ImportFieldViewModel]()
    private var resolveLinksTask: Task<Void, Error>?
    private var actionLinks = [ActionLink]()
    private var webViewFieldsTask: Task<Void, Never>?

    init(
        coordinator: ImportFieldsViewCoordinatorProtocol,
        entityListenersManager: EntityListenersManager,
        externalContent: ExternalContent,
        contextProvider: ContextProvider
    ) {
        self.coordinator = coordinator
        self.externalContent = externalContent
        viewContext = contextProvider.viewContext
        super.init()
        cancellable = entityListenersManager.add(listener: self)
    }

    func loadSharedContent() {
        Task {
            await run { () throws(JournalError) in
                let fetchRequest = ActionLink.makeDefaultFetchRequest()
                try actionLinks.append(contentsOf: viewContext.journal.fetch(fetchRequest))
                try await attachmentFields.append(contentsOf: makeAttachmentFields())
                text = try await externalContent.load(TextRequest())
            }
        }
    }

    private func makeAttachmentFields() async throws(JournalError) -> [ImportFieldViewModel] {
        var fields = [ImportFieldViewModel]()
        let attachmentContentArray = try await externalContent.load(FilesRequest())
        for attachmentContent in attachmentContentArray {
            let attachment = try makeAttachment(attachmentContent)
            let field = Field(id: UUID(), title: "File", kind: .attachment(.init(id: attachment.id, fileName: attachment.fileName)))
            let fieldViewModel = ImportFieldViewModel(field: field)
            fields.append(fieldViewModel)
        }
        return fields
    }

    private func makeActionLinkFields(for text: String) throws(JournalError) -> [ImportFieldViewModel] {
        var fields = [ImportFieldViewModel]()
        for actionLink in actionLinks {
            let matches = try matches(in: text, using: actionLink)
            for match in matches {
                let field = Field(id: UUID(), title: actionLink.title, kind: .actionLink(linkId: actionLink.id, variableValues: match))
                let fieldViewModel = ImportFieldViewModel(field: field)
                fields.append(fieldViewModel)
            }
        }
        return fields
    }

    func showNotePicker() {
        coordinator?.showNotePicker(onFinish: { [weak self] in
            self?.pickedNote = $0
        })
    }

    func cancel() {
        coordinator?.cancelSharing()
    }

    func save() {
        Task {
            await run { () throws(JournalError) in
                let note: Note
                let existingFields: [Field]
                switch pickedNote {
                case .note(let pickedNote):
                    note = pickedNote
                    existingFields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: note.data))
                case .newNoteIn(let folder):
                    note = Note.insert(context: viewContext, folder: folder)
                    existingFields = []
                case nil:
                    note = Note.insert(context: viewContext, folder: nil)
                    existingFields = []
                }
                let selectedFields = fields.filter(\.selected).map(\.field)
                let allFields = existingFields + selectedFields
                let data = try JournalError.wrap(JSONEncoder().encode(allFields))
                do throws(JournalError) {
                    try note.change(data: data)
                    try viewContext.journal.saveOrRollback()
                } catch {
                    throw error
                }
                coordinator?.completeSharing()
                if openInApp {
                    try coordinator?.openNoteInApp(noteId: note.id.uuidString)
                }
            }
        }
    }

    private func makeAttachment(_ attachment: AttachmentContent) throws(JournalError) -> Attachment {
        let data: Data
        let fileName: String
        switch attachment {
        case .image(let image, let name):
            data = try image.jpegData(compressionQuality: 0.9).unwrap()
            fileName = name ?? UUID().uuidString + ".jpg"
        case .fileURL(let url):
            fileName = url.lastPathComponent
            data = try JournalError.wrap(Data(contentsOf: url))
        case .data(let d, let f):
            data = d
            fileName = f
        }
        return Attachment.insert(context: viewContext, data: data, fileName: fileName)
    }

    private func updateFields() throws(JournalError) {
        fields.removeAll(keepingCapacity: true)
        for substring in text.components(separatedBy: .newlines) {
            fields.append(ImportFieldViewModel(field: Field(id: UUID(), title: "Text", kind: .text(substring))))
        }
        try fields.append(contentsOf: makeActionLinkFields(for: text))
        try fields.append(contentsOf: makeActionLinkFields(for: resolvedLinks))
        fields.append(contentsOf: attachmentFields)
    }

    private func showWebView(_ url: URL) {
        let url = Binding<URL?>(get: { url }, set: { [weak self] url in
            guard let url else { return }
            self?.onWebViewURLChanged(url)
        })
        webViewState = nil
        coordinator?.showWebView(url, state: _webViewState)
    }

    private func onWebViewURLChanged(_ url: URL) {
        guard webViewState != .finishing else { return }
        webViewFieldsTask?.cancel()
        webViewFieldsTask = Task {
            do {
                let newFields = try makeActionLinkFields(for: url.absoluteString)
                if !newFields.isEmpty {
                    webViewState = .waitingNewWebViewFields
                    try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
                    webViewState = .finishing
                    try await Task.sleep(nanoseconds: NSEC_PER_SEC)
                    await coordinator?.dismissWebView()
                    try updateFields()
                }
            } catch is CancellationError {
                return
            } catch let error as JournalError {
                await show(error)
            } catch {
                await show(.unexpected(localizedDescription: error.localizedDescription, originalError: error))
            }
        }
    }

    private func show(_ error: JournalError) async {
        await coordinator?.dismissWebView()
        self.error = error
        log(error)
    }

    func resolveLinks() {
        let links = detectLinks(in: text)
        let unresolvedLinks = links.filter({ !resolvedLinks.keys.contains($0) })
        guard !unresolvedLinks.isEmpty else { return }
        resolveLinksTask?.cancel()
        resolveLinksTask = Task {
            defer {
                isLinkResolving = false
            }
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_MSEC * 500)
                isLinkResolving = true
                try await resolve(unresolvedLinks)
            } catch let error as JournalError {
                await show(error)
            } catch is CancellationError {
                return
            } catch {
                await show(.unexpected(localizedDescription: error.localizedDescription, originalError: error))
            }
        }
    }

    private func resolve(_ links: [URL]) async throws {
        try await withThrowingTaskGroup { group in
            for link in links {
                let resolver = URLResolver()
                group.addTask {
                    let resolved = try await resolver.resolve(link)
                    return (link, resolved)
                }
            }
            var needsCookieConsent = false
            for try await (link, resolved) in group {
                if resolved.absoluteString.contains("consent.google.com") {
                    needsCookieConsent = true
                } else {
                    resolvedLinks[link] = resolved
                }
            }
            self.needsCookieConsent = needsCookieConsent
        }
    }

    private func makeActionLinkFields(for links: [URL: URL]) throws(JournalError) -> [ImportFieldViewModel] {
        var resolvedURLFields = [ImportFieldViewModel]()
        for (_, resolvedURL) in links {
            let fields = try makeActionLinkFields(for: resolvedURL.absoluteString)
            resolvedURLFields.append(contentsOf: fields)
        }
        return resolvedURLFields
    }

    private func detectLinks(in string: String) -> [URL] {
        run { () throws(JournalError) in
            let detector = try JournalError.wrap(NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue))
            let matches = detector.matches(in: string, options: [], range: NSRange(string.startIndex..., in: string))
            return matches.compactMap(\.url)
        } ?? []
    }
}
