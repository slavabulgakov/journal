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
        guard !field.kind.isEmpty else { return String(localized: "Empty") }
        switch field.kind {
        case .text(let text):
            return text
        case .phoneNumber(let phoneNumber):
            return phoneNumber
        case .customFieldDefinition(_, _, let variableValues):
            let tuples: [(variable: String, value: String)] = variableValues
                .map({ (variable: $0.key, value: $0.value) })
                .sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
            return tuples.map({ variable, value in "\(variable):\(String.nonBreakingSpace)\(value)" }).joined(separator: ", ")
        case .attachment(let attachment):
            return attachment?.fileName ?? ""
        case .location(let lat, let lon):
            return "\(lat), \(lon)"
        case .unsupported: return String(localized: "Unsupported")
        }
    }
}
