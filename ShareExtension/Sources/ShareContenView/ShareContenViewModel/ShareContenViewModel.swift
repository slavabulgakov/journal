import Combine
import CoreData
import SwiftUI

@MainActor
final class ShareContenViewModel: BaseViewModel {
    let coordinator: ShareContenViewCoordinator
    @Published var pickedNote: Note?
    @Published var text: String = ""
    @Published var fields = [FieldViewModel]()
    @Published var openInApp = false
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
    private var cancellable: AnyCancellable?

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
                if !text.isEmpty {
                    fields.append(FieldViewModel(field: Field(id: UUID(), title: "Text", kind: .text(text))))
                }
                try await fields.append(contentsOf: makeAttachmentFields())
                try await fields.append(contentsOf: makeActionLinkFields(for: text))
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

    private func makeActionLinkFields(for text: String) async throws(JournalError) -> [FieldViewModel] {
        var fields = [FieldViewModel]()
        let fetchRequest = ActionLink.makeDefaultFetchRequest()
        let actionLinks = try viewContext.journal.fetch(fetchRequest)
        for actionLink in actionLinks {
            let variableValues = try parse(text: text, actionLink: actionLink).compactMapValues(\.first)
            guard !variableValues.isEmpty else { continue }
            let field = Field(id: UUID(), title: actionLink.title, kind: .actionLink(linkId: actionLink.id, variableValues: variableValues))
            let fieldViewModel = FieldViewModel(field: field)
            fields.append(fieldViewModel)
        }
        return fields
    }

    func showNotePicker() {
        coordinator.showNotePicker(onFinish: { [weak self] in
            self?.pickedNote = $0
        })
    }

    func cancel() {
        coordinator.cancelSharing()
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
                coordinator.completeSharing()
                if openInApp {
                    try coordinator.openNoteInApp(noteId: note.id.uuidString)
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
}
