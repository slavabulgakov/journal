import Foundation

enum Kind: CustomStringConvertible, Codable {
    case text
    case number
    case note
    case custom(UUID)

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .note: return "note"
        case .custom(let name): return "custom(\(name))"
        }
    }

    init(kind: KindFull) throws {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .note: self = .note
        case .custom(let entity): self = .custom(entity.id)
        case .undefined: throw "Cannot save `undefined` kind"
        }
    }
}
