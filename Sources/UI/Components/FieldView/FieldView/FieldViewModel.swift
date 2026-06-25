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
    private let note: Note?
    private var isEmpty: Bool {
        switch kind {
        case .text(let text): text.isEmpty
        case .phoneNumber(let phoneNumber, _): phoneNumber.isEmpty
        case .customFieldDefinition(_, _, let values): values.isEmpty
        case .attachment(let attachmentId, _): attachmentId == nil
        case .unsupported: false
        }
    }
    static let maxRecentActionsCount = 100

    init(_ field: Field, note: Note?, viewContext: NSManagedObjectContext, showFile: @escaping (URL) -> Void) {
        id = field.id
        title = field.title
        self.showFile = showFile
        self.note = note
        kind = Kind(field.kind, viewContext: viewContext)
        self.viewContext = viewContext
    }

    private let viewContext: NSManagedObjectContext

    private func makeActions(for kind: Kind) throws(JournalError) -> [Action] {
        var actions = [Action]()
        switch kind {
        case .text:
            actions.append(CopyAction(value: value))
        case .phoneNumber(let phoneNumber, let customFieldDefinition):
            let variableValues = try customFieldDefinition.value?.phoneNumberVariableValues(phoneNumber) ?? [:]
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
            actions.append(CopyAction(value: phoneNumber))
        case .customFieldDefinition(_, let customFieldDefinition, let variableValues):
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
            actions.append(CopyAction(value: value))
        case .attachment(_, let attachment):
            if let attachment = try attachment.value {
                actions.append(AttachmentShowAction(attachment, showFile: showFile))
            }
        case .unsupported: break
        }
        return actions
    }

    private func makeCustomActions(
        for customFieldDefinition: ValueFetcher<CustomFieldDefinition?>,
        variableValues: [String : String]
    ) throws (JournalError) -> [CustomAction] {
        try customFieldDefinition.value?.actions.map({ action in
            CustomAction(action, variableValues: variableValues)
        }) ?? []
    }

    func execute(_ action: any Action) {
        run { () throws(JournalError) in
            try action.execute()
            saveRecentAction(action)
        }
    }

    private func saveRecentAction(_ action: Action) {
        guard let note, let customAction = action as? CustomAction else { return }

        do throws(JournalError) {
            // Use `maxRecentActionsCount - 1` so that the total number of actions
            // is `maxRecentActionsCount` after the new action is added below.
            try deleteExceedingLimit(Self.maxRecentActionsCount - 1, in: viewContext)
            try ActionEntry.insert(
                into: viewContext,
                title: customAction.title,
                payload: customAction.makeURL(),
                note: note
            )
            try viewContext.journal.save()
        } catch {
            log(error)
        }
    }

    private func deleteExceedingLimit(_ limit: Int, in context: NSManagedObjectContext) throws(JournalError) {
        let request = ActionEntry.makeBaseFetchRequest()
        request.fetchOffset = limit
        let outdated = try context.journal.fetch(request)
        for action in outdated {
            context.delete(action)
        }
    }
}
