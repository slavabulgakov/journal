import Foundation

enum Kind: CustomStringConvertible, Codable {
    struct Attachment: Codable {
        let id: UUID
        let fileName: String
    }

    enum CodingKeys: CodingKey {
        case text
        case number
        case note
        case custom
        case attachment
    }

    enum TextCodingKeys: CodingKey {
        case text
    }

    enum CustomCodingKeys: CodingKey {
        case fieldId
        case values
    }

    enum AttachmentCodingKeys: CodingKey {
        case attachment
    }

    case text(String)
    case number(String)
    case note(String)
    case custom(fieldId: UUID, values: [String])
    case attachment(Attachment?)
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
            // Invalid number of keys found, expected one.
            throw JournalError.unexpected()
        }
        switch onlyKey {
        case .text:
            let nestedContainer = try container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .text)
            self = .text(try nestedContainer.decode(String.self, forKey: .text))
        case .number:
            let nestedContainer = try container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .number)
            self = .number(try nestedContainer.decode(String.self, forKey: .text))
        case .note:
            let nestedContainer = try container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .note)
            self = .note(try nestedContainer.decode(String.self, forKey: .text))
        case .custom:
            let nestedContainer = try container.nestedContainer(keyedBy: CustomCodingKeys.self, forKey: .custom)
            let fieldId = try nestedContainer.decode(UUID.self, forKey: .fieldId)
            let values = try nestedContainer.decode([String].self, forKey: .values)
            self = .custom(fieldId: fieldId, values: values)
        case .attachment:
            let nestedContainer = try container.nestedContainer(keyedBy: AttachmentCodingKeys.self, forKey: .attachment)
            self = .attachment(try nestedContainer.decodeIfPresent(Attachment.self, forKey: .attachment))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .text(let value):
            var nestedContainer = container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .text)
            try nestedContainer.encode(value, forKey: .text)
        case .number(let value):
            var nestedContainer = container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .number)
            try nestedContainer.encode(value, forKey: .text)
        case .note(let value):
            var nestedContainer = container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .note)
            try nestedContainer.encode(value, forKey: .text)
        case .custom(let fieldId, let values):
            var nestedContainer = container.nestedContainer(keyedBy: CustomCodingKeys.self, forKey: .custom)
            try nestedContainer.encode(fieldId, forKey: .fieldId)
            try nestedContainer.encode(values, forKey: .values)
        case .attachment(let attachment):
            var nestedContainer = container.nestedContainer(keyedBy: AttachmentCodingKeys.self, forKey: .attachment)
            try nestedContainer.encodeIfPresent(attachment, forKey: .attachment)
        case .unsupported:
            throw JournalError.unexpected()
        }
    }
}
