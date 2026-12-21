import CoreData
import SwiftUI

final class FieldViewModel: BaseFieldViewModel {
    var kind: Kind

    var value: String {
        guard !isEmpty else { return "Empty" }
        switch kind {
        case .text(let text):
            return text
        case .phoneNumber(let phoneNumber, _):
            return phoneNumber
        case .customFieldDefinition(_, _, _, let variableValues):
            let tuples: [(variable: String, value: String)] = variableValues
                .map({ (variable: $0.key, value: $0.value) })
                .sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
            let hasMultipleVariables = tuples.count > 1
            return tuples.map { variable, value in
                hasMultipleVariables ? "\(variable):\(String.nonBreakingSpace)\(value)" : value
            }
            .joined(separator: ", ")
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

    private let showFile: (URL) -> Void
    private var isEmpty: Bool {
        switch kind {
        case .text(let text), .phoneNumber(let text, _):
            text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .customFieldDefinition(_, _, _, let values):
            values.values.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        case .attachment(let attachmentId, _):
            attachmentId == nil
        case .unsupported:
            false
        }
    }

    init(_ field: Field, note: Note, viewContext: NSManagedObjectContext, showFile: @escaping (URL) -> Void) {
        self.showFile = showFile
        kind = Kind(field.kind, viewContext: viewContext)
        super.init(id: field.id, title: field.title, note: note, viewContext: viewContext)
    }

    override func makeCustomActions() throws(JournalError) -> [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .attachment, .unsupported:
            break
        case .phoneNumber(let phoneNumber, let customFieldDefinition):
            let variableValues = try customFieldDefinition.value?.phoneNumberVariableValues(phoneNumber) ?? [:]
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        case .customFieldDefinition(_, _, let customFieldDefinition, let variableValues):
            try actions.append(contentsOf: makeCustomActions(for: customFieldDefinition, variableValues: variableValues))
        }
        return actions
    }

    override func makeDefaultAction() -> Action? {
        switch kind {
        case .text, .phoneNumber, .customFieldDefinition:
            return CopyAction(value: value)
        case .attachment(_, let attachment):
            return AttachmentShowAction(attachment, showFile: showFile)
        case .unsupported:
            return nil
        }
    }
}
