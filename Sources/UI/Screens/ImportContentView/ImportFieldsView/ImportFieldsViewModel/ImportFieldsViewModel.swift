import Combine
import CoreData
import SwiftUI

@MainActor
final class ImportFieldsViewModel: BaseViewModel {
    @Published var pickedNote: PickedNote?
    @Published var fieldViewModels = [ImportFieldViewModel]() {
        didSet {
            isSelectFieldsButtonShown = !fieldViewModels.isEmpty
        }
    }
    @Published var openInApp = false
    @Published var needsCookieConsent: Bool = false
    @Published var isLinkResolving: Bool = false
    @Published var isSelectFieldsButtonShown: Bool = false
    @Published var selectButtonTitle: String = ""
    @Published var text: String = "" {
        didSet {
            guard oldValue != text else { return }
            handleTextOrEditingStateChange()
        }
    }
    var isTextEditorFocused = false {
        didSet {
            guard oldValue != isTextEditorFocused else { return }
            handleTextOrEditingStateChange()
        }
    }
    private let externalContent: ExternalContent
    let viewContext: NSManagedObjectContext
    private var areAllFieldsSelected: Bool {
        fieldViewModels.allSatisfy(\.selected)
    }
    private var resolvedLinks = [URL]() {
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
            let note = note.object(from: viewContext)
            return "\(text) to the note \"\(note.title)\"."
        case .newNoteIn(let folder):
            let folder = folder.object(from: viewContext)
            return "\(text) in a new note in the folder \"\(folder.title)\"."
        case nil:
            return "\(text) in a new note."
        }
    }
    var notePickerButtonText: String {
        switch pickedNote {
        case .note(let note):
            let note = note.object(from: viewContext)
            return note.title
        case .newNoteIn(let folder):
            let folder = folder.object(from: viewContext)
            return "\(folder.title) — New note"
        case nil:
            return "New note"
        }
    }
    private weak var coordinator: ImportFieldsViewCoordinatorProtocol?
    private var cancellables = [AnyCancellable]()
    private var attachmentFieldKinds = [Field.Kind]()
    private var resolveLinksTask: Task<Void, Error>?
    private var customFieldDefinitions = [CustomFieldDefinition]()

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
        entityListenersManager.add(listener: self).store(in: &cancellables)
        $fieldViewModels.map({ fieldViewModels in
            Publishers
                .MergeMany(fieldViewModels.map({ $0.$selected }))
                .receive(on: DispatchQueue.main)
        })
        .switchToLatest()
        .sink(receiveValue: { [weak self] _ in
            guard let self else { return }
            selectButtonTitle = areAllFieldsSelected ? "Deselect all" : "Select all"
        }).store(in: &cancellables)
    }

    func loadSharedContent() {
        Task {
            await run { () throws(JournalError) in
                let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest()
                try customFieldDefinitions.append(contentsOf: viewContext.journal.fetch(fetchRequest))
                try await attachmentFieldKinds.append(contentsOf: makeAttachmentFieldKinds())
                text = try await externalContent.load(TextRequest())
                try updateFields()
            }
        }
    }

    private func makeAttachmentFieldKinds() async throws(JournalError) -> [Field.Kind] {
        var kinds = [Field.Kind]()
        let attachmentContentArray = try await externalContent.load(FilesRequest())
        for attachmentContent in attachmentContentArray {
            let attachment = try makeAttachment(attachmentContent)
            kinds.append(.attachment(.init(id: attachment.id, fileName: attachment.fileName)))
        }
        return kinds
    }

    private func makeCustomFieldKinds(for text: String) throws(JournalError) -> [Field.Kind] {
        var kinds = [Field.Kind]()
        for customFieldDefinition in customFieldDefinitions {
            if customFieldDefinition.isPhoneNumber {
                let phoneNumbers = try extractPhoneNumbers(in: text, using: customFieldDefinition)
                kinds.append(contentsOf: phoneNumbers.map(Field.Kind.phoneNumber))
            } else {
                let variableValuesArray = try extractVariableValues(in: text, using: customFieldDefinition)
                for variableValues in variableValuesArray {
                    kinds.append(.customFieldDefinition(name: customFieldDefinition.name, variableValues: variableValues))
                }
            }
        }
        return kinds
    }

    func showNotePicker() {
        coordinator?.showNotePicker(onFinish: { [weak self] in
            self?.pickedNote = $0
        })
    }

    func cancel() {
        resolveLinksTask?.cancel()
        coordinator?.cancelSharing()
    }

    func save() {
        resolveLinksTask?.cancel()
        run { () throws(JournalError) in
            let existingFields: [Field]
            switch pickedNote {
            case .note(let pickedNote):
                let note = pickedNote.object(from: viewContext)
                existingFields = try JSONDecoder().journal.decode([Field].self, from: note.data)
            case .newNoteIn, nil:
                existingFields = []
            }
            let selectedFields = fieldViewModels.filter(\.selected).map(\.field)
            let allFields = try Note.Fields(from: existingFields + selectedFields)

            let note: Note
            switch pickedNote {
            case .note(let pickedNote):
                note = pickedNote.object(from: viewContext)
            case .newNoteIn(let folder):
                let folder = folder.object(from: viewContext)
                note = Note.insert(into: viewContext, folder: folder)
            case nil:
                note = Note.insert(into: viewContext, folder: nil)
            }

            note.change(allFields)
            try viewContext.journal.saveOrRollback()
            coordinator?.completeSharing()
            if openInApp {
                try coordinator?.openNoteInApp(noteId: note.id.uuidString)
            }
        }
    }

    func onSelectButtonTapped() {
        if areAllFieldsSelected {
            fieldViewModels.forEach({ $0.selected = false })
        } else {
            fieldViewModels.forEach({ $0.selected = true })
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
        var kinds = [(Bool, Field.Kind)]()
        for substring in text.components(separatedBy: .newlines) where !substring.trimmingCharacters(in: .whitespaces).isEmpty {
            kinds.append((true, .text(substring)))
        }
        try kinds.append(contentsOf: makeCustomFieldKinds(for: text).map({ (true, $0) }))
        try kinds.append(contentsOf: makeCustomFieldKinds(for: resolvedLinks.reversed()).map({ (false, $0) }))
        kinds.append(contentsOf: attachmentFieldKinds.map({ (true, $0) }))

        var updatedFieldViewModels = [ImportFieldViewModel]()
        var existingKinds = Set<Field.Kind>()
        var existingFieldViewModels = fieldViewModels
        for (selected, kind) in kinds where !existingKinds.contains(kind) {
            let viewModel = if let index = existingFieldViewModels.firstIndex(where: { $0.field.kind == kind }) {
                existingFieldViewModels.remove(at: index)
            } else {
                ImportFieldViewModel(field: .init(id: UUID(), title: kind.title, kind: kind), selected: selected)
            }
            updatedFieldViewModels.append(viewModel)
            existingKinds.insert(kind)
        }
        fieldViewModels = updatedFieldViewModels
    }

    private func show(_ error: JournalError) async {
        self.error = error
        log(error)
    }

    func resolveLinks() {
        resolveLinksTask?.cancel()
        resolveLinksTask = Task { [weak self] in
            defer {
                self?.isLinkResolving = false
            }
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC)
                guard let self else { return }
                isLinkResolving = true
                resolvedLinks.removeAll()
                let links = detectLinks(in: text)
                guard !links.isEmpty else { return }
                try await resolve(links)
            } catch let error as JournalError {
                await self?.show(error)
            } catch is CancellationError {
                return
            } catch {
                await self?.show(.unexpected(localizedDescription: error.localizedDescription, originalError: error))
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
                } else if !resolvedLinks.contains(resolved) {
                    resolvedLinks.append(resolved)
                }
            }
        } catch let error as JournalError {
            throw error
        } catch {
            throw .unexpected(originalError: error)
        }
    }

    private func makeCustomFieldKinds(for resolvedLinks: [URL]) throws(JournalError) -> [Field.Kind] {
        var kinds = [Field.Kind]()
        for resolvedLink in resolvedLinks {
            let fields = try makeCustomFieldKinds(for: resolvedLink.absoluteString)
            guard !fields.isEmpty else { continue }
            kinds.append(contentsOf: fields)
        }
        return kinds
    }

    private func detectLinks(in string: String) -> [URL] {
        run { () throws(JournalError) in
            let detector = try JournalError.wrap(NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue))
            let matches = detector.matches(in: string, options: [], range: NSRange(string.startIndex..., in: string))
            return matches
                .compactMap(\.url)
                .filter({ url -> Bool in
                    guard let scheme = url.scheme?.lowercased() else { return false }
                    return scheme == "http" || scheme == "https"
                })
        } ?? []
    }

    private func handleTextOrEditingStateChange() {
        guard !isTextEditorFocused else { return }
        run { () throws(JournalError) in
            try updateFields()
            resolveLinks()
        }
    }
}

private extension Field.Kind {
    var title: String {
        switch self {
        case .text: "Text"
        case .phoneNumber: CustomFieldDefinition.phoneNumberName
        case .customFieldDefinition(let name, _): name
        case .attachment: "File"
        case .unsupported: "Unknown"
        }
    }
}
