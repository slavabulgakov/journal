import CoreData
import Combine

final class ExtractFieldsViewModel: BaseViewModel {
    @Published var fieldViewModels = [ImportFieldViewModel]() {
        didSet {
            isSelectFieldsButtonShown = !fieldViewModels.isEmpty
        }
    }
    @Published var needsCookieConsent: Bool = false
    var isLinkResolving: Bool { !resolveLinksTaskIDs.isEmpty }
    @Published var resolveLinksTaskIDs = Set<Int>()
    private var lastResolveLinksTaskID = 0
    @Published var isSelectFieldsButtonShown: Bool = false
    @Published var selectButtonTitle: LocalizedStringResource = ""
    @Published var hasLinks = false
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
    var selectedFields: [Field] { fieldViewModels.filter(\.selected).map(\.field) }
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
    private var cancellable: AnyCancellable?
    private var attachmentFieldKinds = [Field.Kind]()
    private var resolveLinksTask: Task<Void, Error>?
    private var customFieldDefinitions = [CustomFieldDefinition]()

    init(
        externalContent: ExternalContent,
        contextProvider: ContextProvider
    ) {
        self.externalContent = externalContent
        viewContext = contextProvider.viewContext
        super.init()
        cancellable = $fieldViewModels.map({ fieldViewModels in
            Publishers
                .MergeMany(fieldViewModels.map({ $0.$selected }))
                .receive(on: DispatchQueue.main)
        })
        .switchToLatest()
        .sink(receiveValue: { [weak self] _ in
            guard let self else { return }
            selectButtonTitle = areAllFieldsSelected ? "Deselect all" : "Select all"
        })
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
                    guard customFieldDefinition.isLocation else {
                        kinds.append(.customFieldDefinition(identifier: customFieldDefinition.identifier, name: customFieldDefinition.name, variableValues: variableValues))
                        continue
                    }
                    if let lat = variableValues["lat"],
                       let lon = variableValues["lon"] {
                        kinds.append(.location(lat: lat, lon: lon))
                    }
                }
            }
        }
        return kinds
    }

    func cancel() {
        resolveLinksTask?.cancel()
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
        let taskID = lastResolveLinksTaskID
        lastResolveLinksTaskID += 1
        resolveLinksTask = Task { [weak self] in
            defer {
                self?.resolveLinksTaskIDs.remove(taskID)
            }
            do {
                guard let self else { return }
                resolveLinksTaskIDs.insert(taskID)
                try await Task.sleep(nanoseconds: NSEC_PER_SEC)
                resolvedLinks.removeAll()
                let links = detectLinks(in: text)
                hasLinks = !links.isEmpty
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
        case .text: String(localized: "Text")
        case .phoneNumber: String(localized: "Phone number")
        case .customFieldDefinition(_, let name, _): name
        case .attachment: String(localized: "File")
        case .location: String(localized: "Location")
        case .unsupported: String(localized: "Unsupported")
        }
    }
}
