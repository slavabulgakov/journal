import Combine
import CoreData
import SwiftUI

@MainActor
final class ShareContenViewModel: BaseViewModel {
    @Published var pickedNote: PickedNote?
    @Published var fields = [ShareContentFieldViewModel]()
    @Published var openInApp = false
    @Published var webBrowserState: ShareContentWebBrowserState?
    @Published var text: String = "" {
        didSet {
            run { () throws(JournalError) in
                try updateFields()
            }
        }
    }
    @Published var selectedURL: URL? {
        didSet {
            if let url = selectedURL {
                showWebBrowser(url)
            }
        }
    }
    private let externalContent: ExternalContent
    private let viewContext: NSManagedObjectContext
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
    private weak var coordinator: ShareContenViewCoordinatorProtocol?
    private var cancellable: AnyCancellable?
    private var attachmentFields = [ShareContentFieldViewModel]()
    private var webBrowserFields = [ShareContentFieldViewModel]()
    private var actionLinks = [ActionLink]()
    private var webBrowserFieldsTask: Task<Void, Never>?

    init(
        coordinator: ShareContenViewCoordinatorProtocol,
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
                text = try await externalContent.load(TextRequest())
                try await attachmentFields.append(contentsOf: makeAttachmentFields())
                let fetchRequest = ActionLink.makeDefaultFetchRequest()
                try actionLinks.append(contentsOf: viewContext.journal.fetch(fetchRequest))
                try updateFields()
            }
        }
    }

    private func makeAttachmentFields() async throws(JournalError) -> [ShareContentFieldViewModel] {
        var fields = [ShareContentFieldViewModel]()
        let attachmentContentArray = try await externalContent.load(FilesRequest())
        for attachmentContent in attachmentContentArray {
            let attachment = try makeAttachment(attachmentContent)
            let field = Field(id: UUID(), title: "File", kind: .attachment(.init(id: attachment.id, fileName: attachment.fileName)))
            let fieldViewModel = ShareContentFieldViewModel(field: field)
            fields.append(fieldViewModel)
        }
        return fields
    }

    private func makeActionLinkFields(for text: String) throws(JournalError) -> [ShareContentFieldViewModel] {
        var fields = [ShareContentFieldViewModel]()
        for actionLink in actionLinks {
            let matches = try matches(in: text, using: actionLink)
            for match in matches {
                let field = Field(id: UUID(), title: actionLink.title, kind: .actionLink(linkId: actionLink.id, variableValues: match))
                let fieldViewModel = ShareContentFieldViewModel(field: field)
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
                let title: String
                switch pickedNote {
                case .note(let pickedNote):
                    note = pickedNote
                    existingFields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: note.data))
                    title = note.title
                case .newNoteIn(let folder):
                    note = Note.insert(context: viewContext, folder: folder)
                    existingFields = []
                    title = "Untitled"
                case nil:
                    note = Note.insert(context: viewContext, folder: nil)
                    existingFields = []
                    title = "Untitled"
                }
                let selectedFields = fields.filter(\.selected).map(\.field)
                let allFields = existingFields + selectedFields
                let data = try JournalError.wrap(JSONEncoder().encode(allFields))
                try note.change(title: title, data: data)
                try viewContext.journal.saveIfNeeded()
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
        if !text.isEmpty {
            fields.append(ShareContentFieldViewModel(field: Field(id: UUID(), title: "Text", kind: .text(text))))
        }
        try fields.append(contentsOf: makeActionLinkFields(for: text))
        fields.append(contentsOf: attachmentFields)
        fields.append(contentsOf: webBrowserFields)
    }

    private func showWebBrowser(_ url: URL) {
        let url = Binding<URL?>(get: { url }, set: { [weak self] url in
            guard let url else { return }
            self?.onWebBrowserURLChanged(url)
        })
        webBrowserState = nil
        coordinator?.showWebBrowser(url, state: _webBrowserState)
    }

    private func onWebBrowserURLChanged(_ url: URL) {
        guard webBrowserState != .finishing else { return }
        webBrowserFieldsTask?.cancel()
        webBrowserFieldsTask = Task {
            do {
                let newFields = try makeActionLinkFields(for: url.absoluteString)
                if !newFields.isEmpty {
                    webBrowserFields = newFields
                    webBrowserState = .waitingNewWebBrowserFields
                    try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
                    webBrowserState = .finishing
                    try await Task.sleep(nanoseconds: NSEC_PER_SEC)
                    await coordinator?.dismissWebBrowser()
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
        await coordinator?.dismissWebBrowser()
        self.error = error
        log(error)
    }
}
