import CoreData

final class FieldViewModel: BaseViewModel, Identifiable {
    @Published var showingOptions = false
    let id: UUID
    var title: String
    var kind: Kind
    var value: String {
        guard !isEmpty else { return "Empty" }
        switch kind {
        case .text(let text):
            return text
        case .phoneNumber(let phoneNumber, _):
            return phoneNumber
        case .customFieldDefinition(_, _, let variableValues):
            let tuples: [(variable: String, value: String)] = variableValues
                .map({ (variable: $0.key, value: $0.value) })
                .sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
            return tuples.map({ variable, value in "\(variable):\(String.nonBreakingSpace)\(value)" }).joined(separator: ", ")
        case .attachment(let metadata, _):
            return metadata?.fileName ?? ""
        case .unsupported: return "Unsupported"
        }
    }
    var isDisabled: Bool {
        switch kind {
        case .text, .phoneNumber, .customFieldDefinition, .attachment: isEmpty
        case .unsupported: true
        }
    }
    var actions: [Action] {
        guard showingOptions else { return [] }
        return run { () throws(JournalError) in
            try makeActions(for: kind)
        } ?? []
    }
    private let showFile: (URL) -> Void
    private var isEmpty: Bool {
        switch kind {
        case .text(let text): text.isEmpty
        case .phoneNumber(let phoneNumber, _): phoneNumber.isEmpty
        case .customFieldDefinition(_, _, let values): values.isEmpty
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

    private func makeActions(for kind: Kind) throws(JournalError) -> [Action] {
        var actions = [Action]()
        switch kind {
        case .text:
            actions.append(CopyAction(value: value))
        case .phoneNumber(let phoneNumber, let customFieldDefinition):
            let variableValues = try customFieldDefinition.value?.phoneNumberVariableValues(phoneNumber) ?? [:]
            let customActions = try customFieldDefinition
                .value?
                .actions
                .map({ action in CustomAction(action, variableValues: variableValues) }) ?? []
            actions.append(contentsOf: customActions)
            actions.append(CopyAction(value: phoneNumber))
        case .customFieldDefinition(_, let customFieldDefinition, let variableValues):
            let customActions = try customFieldDefinition
                .value?
                .actions
                .map({ action in CustomAction(action, variableValues: variableValues) }) ?? []
            actions.append(contentsOf: customActions)
            actions.append(CopyAction(value: value))
        case .attachment(_, let attachment):
            if let attachment = try attachment.value {
                actions.append(AttachmentShowAction(attachment, showFile: showFile))
            }
        case .unsupported: break
        }
        return actions
    }
}
