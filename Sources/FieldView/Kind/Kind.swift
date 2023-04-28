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
        case .custom(let entity): self = .custom(entity.name)
        case .undefined: throw "Cannot save `undefined` kind"
        }
    }
}
