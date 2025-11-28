import CoreData

final class FieldViewModel: BaseViewModel, Identifiable {
    @Published var showingOptions = false
    let id: UUID
    var title: String
    var kind: Kind
    var value: String {
        guard !isEmpty else { return "Empty" }
        switch kind {
        case .text(let text), .number(let text), .note(let text):
            return text
        case .actionLink(_, _, let variableValues):
            let tuples: [(variable: String, value: String)] = variableValues
                .map({ (variable: $0.key, value: $0.value) })
                .sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
            return tuples.map({ variable, value in "\(variable):\(String.nonBreakingSpace)\(value)" }).joined(separator: ", ")
        case .attachment(let fileName, _):
            return fileName ?? ""
        case .unsupported: return "Unsupported"
        }
    }
    var isDisabled: Bool {
        switch kind {
        case .text, .number, .note, .actionLink, .attachment: isEmpty
        case .unsupported: true
        }
    }
    var actions: [Action] {
        guard showingOptions else { return [] }
        var actions = [Action]()
        switch kind {
        case .text, .number, .note:
            actions.append(CopyAction(value: value))
        case .actionLink(_, let link, let variableValues):
            let schemeActions = run { () throws(JournalError) -> [URLSchemeAction] in
                guard let value = try link.value else { return [] }
                return value
                    .schemes
                    .map({ scheme in URLSchemeAction(scheme, variableValues: variableValues) })
            } ?? []
            actions.append(contentsOf: schemeActions)
            actions.append(CopyAction(value: value))
        case .attachment(_, let attachment):
            run { () throws(JournalError) in
                if let attachment = try attachment.value {
                    actions.append(AttachmentShowAction(attachment, showFile: showFile))
                }
            }
        case .unsupported: break
        }
        return actions
    }
    private let showFile: (URL) -> Void
    private var isEmpty: Bool {
        switch kind {
        case .text(let text), .number(let text), .note(let text): text.isEmpty
        case .actionLink(_, _, let values): values.isEmpty
        case .attachment(let attachmentId, _): attachmentId == nil
        case .unsupported: false
        }
    }

    init(_ field: Field, viewContext: NSManagedObjectContext, showFile: @escaping (URL) -> Void) {
        id = field.id
        title = field.title
        self.showFile = showFile
        kind = Kind(field.kind, viewContext: viewContext)
    }
}
