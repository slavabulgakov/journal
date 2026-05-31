import Foundation

final class ImportFieldViewModel: ObservableObject {
    let field: Field
    @Published var selected: Bool
    var id: UUID { field.id }
    var title: String { field.title }

    init(field: Field, selected: Bool) {
        self.field = field
        self.selected = selected
    }

    var value: String {
        guard !isEmpty else { return "Empty" }
        switch field.kind {
        case .text(let text):
            return text
        case .phoneNumber(let phoneNumber):
            return phoneNumber
        case .customFieldDefinition(_, let variableValues):
            let tuples: [(variable: String, value: String)] = variableValues
                .map({ (variable: $0.key, value: $0.value) })
                .sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
            return tuples.map({ variable, value in "\(variable):\(String.nonBreakingSpace)\(value)" }).joined(separator: ", ")
        case .attachment(let attachment):
            return attachment?.fileName ?? ""
        case .unsupported: return "Unsupported"
        }
    }

    var isEmpty: Bool {
        switch field.kind {
        case .text(let text): text.isEmpty
        case .phoneNumber(let phoneNumber): phoneNumber.isEmpty
        case .customFieldDefinition(_, let values): values.isEmpty
        case .attachment(let attachment): attachment == nil
        case .unsupported: false
        }
    }
}
