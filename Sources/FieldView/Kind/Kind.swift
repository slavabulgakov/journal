import Foundation

enum Kind: CustomStringConvertible, Codable {
    case text(String)
    case number(String)
    case note(String)
    case custom(fieldId: UUID, values: [String])
    case attachment(attachmentId: UUID?)

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .note: return "note"
        case .custom(let id, _): return "custom(\(id))"
        case .attachment: return "attachment"
        }
    }
}
