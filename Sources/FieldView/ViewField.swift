import CoreData

final class ValueFetcher<T> {
    private let fetch: () throws -> T
    private let path: String
    private let line: Int
    private let function: String
    private var _value: Result<T, Error>?
    var value: T {
        get throws {
            switch _value {
            case .success(let success):
                return success
            case .failure(let failure):
                throw failure
            case nil:
                do {
                    let result = try fetch()
                    _value = .success(result)
                    return result
                } catch {
                    _value = .failure(error)
                    assertionFailure()
                    throw SourceLocationError(path: path, line: line, function: function, error: error)
                }
            }
        }
    }

    init(_ fetch: @escaping () throws -> T, path: String = #file, line: Int = #line, function: String = #function) {
        self.fetch = fetch
        self.path = path
        self.line = line
        self.function = function
    }
}

final class ViewField: BaseViewModel, Identifiable {
    enum Content {
        case text(String)
        case number(String)
        case note(String)
        case actionLink(linkId: UUID, link: ValueFetcher<ActionLink>, values: [String])
        case attachment(fileName: String?, attachment: ValueFetcher<Attachment?>)
        case unsupported
    }

    var id: UUID
    var title: String
    var content: Content
    var value: String {
        guard !isEmpty else { return "Empty" }
        switch content {
        case .text(let text), .number(let text), .note(let text):
            return text
        case .actionLink(_, _, let values):
            return values.joined(separator: ", ")
        case .attachment(let fileName, _):
            return fileName ?? ""
        case .unsupported: return "Unsupported"
        }
    }
    var isDisabled: Bool {
        switch content {
        case .text, .number, .note, .actionLink, .attachment: isEmpty
        case .unsupported: true
        }
    }
    var actions: [Action] {
        var actions = [Action]()
        switch content {
        case .text, .number, .note:
            actions.append(CopyAction(value: value))
        case .actionLink(_, let link, let values):
            let x = run {
                try link.value
                    .schemes
                    .enumerated()
                    .map({ id, element in URLSchemeAction(entity: element, values: values) })
            } ?? []
            actions.append(contentsOf: x)
            actions.append(CopyAction(value: value))
        case .attachment(_, let attachment):
            run {
                if let attachment = try attachment.value {
                    actions.append(AttachmentShowAction(attachment: attachment, showFile: showFile))
                }
            }
        case .unsupported: break
        }
        return actions
    }
    private let showFile: (URL) -> Void
    private var isEmpty: Bool {
        switch content {
        case .text(let text), .number(let text), .note(let text): text.isEmpty
        case .actionLink(_, _, let values): values.isEmpty
        case .attachment(let attachmentId, _): attachmentId == nil
        case .unsupported: false
        }
    }

    init(_ field: FieldDTO, context: NSManagedObjectContext, showFile: @escaping (URL) -> Void) {
        id = field.id
        title = field.title
        self.showFile = showFile
        switch field.kind {
        case .text(let string):
            content = .text(string)
        case .number(let string):
            content = .number(string)
        case .note(let string):
            content = .note(string)
        case .actionLink(let linkId, let values):
            let fetcher = ValueFetcher<ActionLink>({ try Self.fetchActionLink(context, id: linkId) })
            content = .actionLink(linkId: linkId, link: fetcher, values: values)
        case .attachment(let a):
            let attachment = ValueFetcher<Attachment?>({ try a.map({ try Self.fetchAttachment(context, id: $0.id) }) })
            content = .attachment(fileName: a?.fileName, attachment: attachment)
        case .unsupported:
            content = .unsupported
        }
    }

    private static func fetchActionLink(_ context: NSManagedObjectContext, id: UUID) throws -> ActionLink {
        let fetchRequest = ActionLink.sortedFetchRequest
        fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Journal.ActionLink.id), id as CVarArg)
        return try context.fetch(fetchRequest).first.unwrap()
    }

    private static func fetchAttachment(_ context: NSManagedObjectContext, id: UUID) throws -> Attachment {
        let fetchRequest = Attachment.sortedFetchRequest
        fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), id as CVarArg)
        return try context.fetch(fetchRequest).first.unwrap()
    }
}
