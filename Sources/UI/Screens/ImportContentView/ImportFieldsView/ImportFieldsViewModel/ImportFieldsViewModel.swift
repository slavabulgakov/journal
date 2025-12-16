import Combine
import CoreData
import SwiftUI

@MainActor
final class ImportFieldsViewModel: BaseViewModel {
    @Published var pickedNote: PickedNote?
    @Published var fields = [ImportFieldViewModel]()
    @Published var openInApp = false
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
    private let externalContent: ExternalContent
    private let viewContext: NSManagedObjectContext
    private var resolvedLinks: [URL: [ImportFieldViewModel]] = [:] {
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
                let field = Field(id: UUID(), title: actionLink.name, kind: .actionLink(name: actionLink.name, variableValues: match))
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
                    note = Note.insert(into: viewContext)
                    note.folder = folder
                    existingFields = []
                case nil:
                    note = Note.insert(into: viewContext)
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
            data = try url.secure.access { url throws(JournalError) in
                try JournalError.wrap(Data(contentsOf: url))
            }
        case .data(let d, let f):
            data = d
            fileName = f
        }
        return Attachment.insert(context: viewContext, data: data, fileName: fileName)
    }

    private func updateFields() throws(JournalError) {
        fields.removeAll(keepingCapacity: true)
        for substring in text.components(separatedBy: .newlines) where !substring.trimmingCharacters(in: .whitespaces).isEmpty {
            fields.append(ImportFieldViewModel(field: Field(id: UUID(), title: "Text", kind: .text(substring))))
        }
        try fields.append(contentsOf: makeActionLinkFields(for: text))
        fields.append(contentsOf: resolvedLinks.values.flatMap(\.self))
        fields.append(contentsOf: attachmentFields)
    }

    private func show(_ error: JournalError) async {
        self.error = error
        log(error)
    }

    func resolveLinks() {
        let links = detectLinks(in: text)
        guard !links.isEmpty else { return }
        resolveLinksTask?.cancel()
        resolveLinksTask = Task {
            defer {
                isLinkResolving = false
            }
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC)
                isLinkResolving = true
                try await resolve(links)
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
        try await withThrowingTaskGroup(of: Void.self) { group in
            for link in links {
                group.addTask {
                    try await self.resolve(link)
                }
            }
            needsCookieConsent = false
            try await group.waitForAll()
        }
    }

    private func resolve(_ link: URL) async throws(JournalError) {
        let stream = URLResolver.resolve(link)
        do {
            for try await resolved in stream {
                if resolved.absoluteString.contains("consent.google.com") {
                    needsCookieConsent = true
                    resolveLinksTask?.cancel()
                } else {
                    let fields = try makeActionLinkFields(for: resolved.absoluteString)
                    if !fields.isEmpty {
                        // "last wins": Только последнее успешное разрешение ссылки будет сохранено, потому что первые ссылки Google Maps содержат 0,0 координаты.
                        resolvedLinks[link, default: []] = fields
                    }
                }
            }
        } catch let error as JournalError {
            throw error
        } catch {
            throw .unexpected(originalError: error)
        }
    }

    private func makeActionLinkFields(for links: [URL: [URL]]) throws(JournalError) -> [ImportFieldViewModel] {
        var resolvedURLFields = [URL: [ImportFieldViewModel]]()
        for (link, resolvedLinks) in links {
            for resolvedLink in resolvedLinks {
                let fields = try makeActionLinkFields(for: resolvedLink.absoluteString)
                guard !fields.isEmpty else { continue }
                resolvedURLFields[link] = fields
            }
        }
        return resolvedURLFields.values.flatMap({ $0 })
    }

    private func detectLinks(in string: String) -> [URL] {
        run { () throws(JournalError) in
            let detector = try JournalError.wrap(NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue))
            let matches = detector.matches(in: string, options: [], range: NSRange(string.startIndex..., in: string))
            return matches.compactMap(\.url)
        } ?? []
    }
}
