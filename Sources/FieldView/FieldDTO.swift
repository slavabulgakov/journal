import SwiftUI

final class FieldDTO: Identifiable, ObservableObject, Codable {
    var id: UUID
    var title: String
    var kind: Kind
    var value: String

    init(id: UUID, title: String, kind: Kind, value: String) {
        self.id = id
        self.title = title
        self.kind = kind
        self.value = value
    }

    init(_ field: FieldViewModel) throws {
        id = field.id
        title = field.title
        kind = try Kind(kind: field.kind)
        value = field.value
    }
}

enum Kind: CustomStringConvertible, Codable {
    case text
    case number
    case scheme(String)

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
            case .scheme(let name): return "scheme(\(name))"
        }
    }

    init(kind: KindFull) throws {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .custom(let entity): self = .scheme(entity.name!)
        case .undefined: throw "Cannot save `underfined` kind"
        }
    }
}
