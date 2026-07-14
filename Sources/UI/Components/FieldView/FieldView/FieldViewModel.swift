import CoreData

final class FieldViewModel: BaseViewModel, Identifiable {
    @Published var showingOptions = false
    @Published var isRunningDefaultAction: Bool = false
    var runningDefaultActionTitle: String = ""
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
            try makeActions()
        } ?? []
    }
    private let showFile: (URL) -> Void
    private let note: Note
    private let viewContext: NSManagedObjectContext
    private var isEmpty: Bool {
        switch kind {
        case .text(let text), .phoneNumber(let text, _):
            text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .customFieldDefinition(_, _, let values):
            values.values.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        case .attachment(let attachmentId, _):
            attachmentId == nil
        case .unsupported:
            false
        }
    }

    init(_ field: Field, note: Note, viewContext: NSManagedObjectContext, showFile: @escaping (URL) -> Void) {
        id = field.id
        title = field.title
        self.showFile = showFile
        self.note = note
        kind = Kind(field.kind, viewContext: viewContext)
        self.viewContext = viewContext
    }

    private func makeActions() throws(JournalError) -> [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .attachment, .unsupported:
            break
        case .phoneNumber(let phoneNumber, let customFieldDefinition):
            let variableValues = try customFieldDefinition.value?.phoneNumberVariableValues(phoneNumber) ?? [:]
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        case .customFieldDefinition(_, let customFieldDefinition, let variableValues):
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        }
        if let action = try makeDefaultAction() {
            actions.append(action)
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
            try saveRecentAction(action)
        }
    }

    func executeDefaultAction() {
        run { () throws(JournalError) in
            try makeDefaultAction()?.execute()
        }
    }

    private func makeDefaultAction() throws(JournalError) -> Action? {
        var action: Action?
        switch kind {
        case .text, .phoneNumber, .customFieldDefinition:
            runningDefaultActionTitle = "Copied"
            action = CopyAction(value: value)
        case .attachment(_, let attachment):
            if let attachment = try attachment.value {
                runningDefaultActionTitle = "Showing..."
                action = AttachmentShowAction(attachment, showFile: showFile)
            }
        case .unsupported:
            break
        }
        if let action {
            return DecoratorAction(action: action) { [weak self] in
                guard let self else { return }
                self.isRunningDefaultAction = true
                Task {
                    do {
                        try await Task.sleep(nanoseconds: NSEC_PER_SEC)
                    } catch {}
                    self.isRunningDefaultAction = false
                }
            }
        }
        return nil
    }

    private func saveRecentAction(_ action: Action) throws(JournalError) {
        guard let customAction = action as? CustomAction else { return }
        let payload = try customAction.makeURL()
        RecentAction.saveNew(
            into: viewContext,
            title: customAction.title,
            payload: payload,
            note: note,
            noteTitle: note.title
        )
    }
}
