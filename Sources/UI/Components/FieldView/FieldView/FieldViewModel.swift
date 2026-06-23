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

    func execute(_ action: any Action) {
        run { () throws(JournalError) in
            try action.execute()
            try saveRecentActionIfNeeded(action)
        }
    }

    private func saveRecentActionIfNeeded(_ action: any Action) throws(JournalError) {
        guard let note, let replayData = try makeReplayData(from: action) else { return }

        // Use `Constants.maxRecentActionsCount - 1` so that the total number of actions
        // is `Constants.maxRecentActionsCount` after the new action is added below.
        try ActionEntry.pruneOlderThanLimit(Constants.maxRecentActionsCount - 1, in: viewContext)
        ActionEntry.insert(
            into: viewContext,
            title: replayData.title,
            actionType: replayData.actionType,
            payload: replayData.payload,
            note: note
        )
        try viewContext.journal.save()
    }

    private func makeReplayData(from action: any Action) throws(JournalError) -> (title: String, actionType: ActionEntry.ActionType, payload: String)? {
        if let action = action as? CustomAction {
            return (
                title: action.title,
                actionType: .url,
                payload: try action.makeReplayPayload()
            )
        }
        if let action = action as? CopyAction {
            return (
                title: action.title,
                actionType: .copy,
                payload: action.makeReplayPayload()
            )
        }
        return nil
    }
}
