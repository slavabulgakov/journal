import Combine
import CoreData
import SwiftUI

@MainActor
final class ShareContenViewModel: BaseViewModel {
    @Published var pickedNote: Note?
    @Published var text: String = "" {
        didSet {
            run { () throws(JournalError) in
                try updateFields()
            }
        }
    }
    @Published var fields = [FieldViewModel]()
    @Published var openInApp = false
    @Published var selectedURL: URL? {
        didSet {
            if let url = selectedURL {
                showBrowser(url)
            }
        }
    }
    @Published var browserState: ShareContentBrowserState?
    var saveButtonTitle: String { openInApp ? "Open in App" : "Save" }
    var notePickerButtonFooterText: String {
        let text = "The selected fields will be saved"
        if let pickedNote {
            return "\(text) to the note \"\(pickedNote.title)\"."
        } else {
            return "\(text) in a new note."
        }
    }
    private let externalContent: ExternalContent
    private let viewContext: NSManagedObjectContext
    private weak var coordinator: ShareContenViewCoordinator?
    private var cancellable: AnyCancellable?
    private var attachmentFields = [FieldViewModel]()
    private var browserFields = [FieldViewModel]()
    private var actionLinks = [ActionLink]()
    private var timer: Timer?

    init(
        coordinator: ShareContenViewCoordinator,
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

    private func makeAttachmentFields() async throws(JournalError) -> [FieldViewModel] {
        var fields = [FieldViewModel]()
        let attachmentContentArray = try await externalContent.load(FilesRequest())
        for attachmentContent in attachmentContentArray {
            let attachment = try makeAttachment(attachmentContent)
            let field = Field(id: UUID(), title: "File", kind: .attachment(.init(id: attachment.id, fileName: attachment.fileName)))
            let fieldViewModel = FieldViewModel(field: field)
            fields.append(fieldViewModel)
        }
        return fields
    }

    private func makeActionLinkFields(for text: String) throws(JournalError) -> [FieldViewModel] {
        var fields = [FieldViewModel]()
        for actionLink in actionLinks {
            let matches = try matches(in: text, using: actionLink)
            for variableValues in matches {
                let field = Field(id: UUID(), title: actionLink.title, kind: .actionLink(linkId: actionLink.id, variableValues: variableValues))
                let fieldViewModel = FieldViewModel(field: field)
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
                if let pickedNote {
                    note = pickedNote
                    existingFields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: note.data))
                    title = note.title
                } else {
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
            fields.append(FieldViewModel(field: Field(id: UUID(), title: "Text", kind: .text(text))))
        }
        try fields.append(contentsOf: makeActionLinkFields(for: text))
        fields.append(contentsOf: attachmentFields)
        fields.append(contentsOf: browserFields)
    }

    private func showBrowser(_ url: URL) {
        let url = Binding<URL?>(get: { url }, set: { [weak self] url in
            guard let url else { return }
            self?.onBrowserURLChanged(url)
        })
        browserState = nil
        coordinator?.showBrowser(url, state: _browserState)
    }

    private func onBrowserURLChanged(_ url: URL) {
        do throws(JournalError) {
            let newFields = try makeActionLinkFields(for: url.absoluteString)
            if !newFields.isEmpty {
                browserFields = newFields
                timer?.invalidate()
                timer = Timer.scheduledTimer(timeInterval: 2, target: self, selector: #selector(dismissBrowser), userInfo: nil, repeats: false)
                browserState = .waitingNewBrowserFields
            }
        } catch {
            coordinator?.dismissBrowser { [weak self] in
                self?.error = error
                log(error)
            }
        }
    }

    @objc private func dismissBrowser() {
        browserState = .finishing
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [coordinator] in
            coordinator?.dismissBrowser { [weak self] in
                self?.run { () throws(JournalError) in
                    try self?.updateFields()
                }
            }
        }
    }
}
