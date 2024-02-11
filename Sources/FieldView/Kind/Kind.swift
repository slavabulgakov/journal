import Foundation

enum Kind: CustomStringConvertible, Codable {
    enum CodingKeys: CodingKey {
        case text
        case number
        case note
        case custom
        case attachment
    }

    enum TextCodingKeys: CodingKey {
        case value
    }

    enum NumberCodingKeys: CodingKey {
        case value
    }

    enum NoteCodingKeys: CodingKey {
        case value
    }

    enum CustomCodingKeys: CodingKey {
        case fieldId
        case values
    }

    enum AttachmentCodingKeys: CodingKey {
        case attachmentId
    }

    case text(String)
    case number(String)
    case note(String)
    case custom(fieldId: UUID, values: [String])
    case attachment(attachmentId: UUID?)
    case unsupported

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .note: return "note"
        case .custom(let id, _): return "custom(\(id))"
        case .attachment: return "attachment"
        case .unsupported: return "unsupported"
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        var allKeys = ArraySlice(container.allKeys)
        guard let onlyKey = allKeys.popFirst() else {
            log(log: "Opened the field with unsupported type.", type: .debug)
            self = .unsupported
            return
        }
        guard allKeys.isEmpty else {
            throw DecodingError.typeMismatch(Kind.self, DecodingError.Context.init(codingPath: container.codingPath, debugDescription: "Invalid number of keys found, expected one.", underlyingError: nil))
        }
        switch onlyKey {
        case .text:
            let nestedContainer = try container.nestedContainer(keyedBy: Kind.TextCodingKeys.self, forKey: .text)
            self = Kind.text(try nestedContainer.decode(String.self, forKey: Kind.TextCodingKeys.value))
        case .number:
            let nestedContainer = try container.nestedContainer(keyedBy: Kind.NumberCodingKeys.self, forKey: .number)
            self = Kind.number(try nestedContainer.decode(String.self, forKey: Kind.NumberCodingKeys.value))
        case .note:
            let nestedContainer = try container.nestedContainer(keyedBy: Kind.NoteCodingKeys.self, forKey: .note)
            self = Kind.note(try nestedContainer.decode(String.self, forKey: Kind.NoteCodingKeys.value))
        case .custom:
            let nestedContainer = try container.nestedContainer(keyedBy: Kind.CustomCodingKeys.self, forKey: .custom)
            self = Kind.custom(fieldId: try nestedContainer.decode(UUID.self, forKey: Kind.CustomCodingKeys.fieldId), values: try nestedContainer.decode([String].self, forKey: Kind.CustomCodingKeys.values))
        case .attachment:
            let nestedContainer = try container.nestedContainer(keyedBy: Kind.AttachmentCodingKeys.self, forKey: .attachment)
            self = Kind.attachment(attachmentId: try nestedContainer.decodeIfPresent(UUID.self, forKey: Kind.AttachmentCodingKeys.attachmentId))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .text(let a0):
            var nestedContainer = container.nestedContainer(keyedBy: Kind.TextCodingKeys.self, forKey: .text)
            try nestedContainer.encode(a0, forKey: Kind.TextCodingKeys.value)
        case .number(let a0):
            var nestedContainer = container.nestedContainer(keyedBy: Kind.NumberCodingKeys.self, forKey: .number)
            try nestedContainer.encode(a0, forKey: Kind.NumberCodingKeys.value)
        case .note(let a0):
            var nestedContainer = container.nestedContainer(keyedBy: Kind.NoteCodingKeys.self, forKey: .note)
            try nestedContainer.encode(a0, forKey: Kind.NoteCodingKeys.value)
        case .custom(let fieldId, let values):
            var nestedContainer = container.nestedContainer(keyedBy: Kind.CustomCodingKeys.self, forKey: .custom)
            try nestedContainer.encode(fieldId, forKey: Kind.CustomCodingKeys.fieldId)
            try nestedContainer.encode(values, forKey: Kind.CustomCodingKeys.values)
        case .attachment(let attachmentId):
            var nestedContainer = container.nestedContainer(keyedBy: Kind.AttachmentCodingKeys.self, forKey: .attachment)
            try nestedContainer.encodeIfPresent(attachmentId, forKey: Kind.AttachmentCodingKeys.attachmentId)
        case .unsupported:
            throw JournalError.unexpected()
        }
    }
}
