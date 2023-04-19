import SwiftUI

final class FieldDTO: Identifiable, ObservableObject, Codable {
    var id: UUID
    var title: String
    var kind: Kind
    var values: [String]

    init(id: UUID, title: String, kind: Kind, values: [String]) {
        self.id = id
        self.title = title
        self.kind = kind
        self.values = values
    }

    init(_ field: FieldViewModel) throws {
        id = field.id
        title = field.title
        kind = try Kind(kind: field.kind)
        values = field.values.map(\.text)
    }
}

enum Kind: CustomStringConvertible, Codable {
    case text
    case number
    case custom(String)

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .custom(let name): return "scheme(\(name))"
        }
    }

    init(kind: KindFull) throws {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .custom(let entity): self = .custom(entity.name!)
        case .undefined: throw "Cannot save `undefined` kind"
        }
    }
}
