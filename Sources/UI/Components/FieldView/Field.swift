import SwiftUI

struct Field: Codable {
    let id: UUID
    let title: String
    let kind: Kind

    enum Kind: CustomStringConvertible, Codable {
        struct Attachment: Codable {
            let id: UUID
            let fileName: String
        }

        enum CodingKeys: CodingKey {
            case text
            case number
            case note
            case actionLink
            case attachment
        }

        enum TextCodingKeys: CodingKey {
            case text
        }

        enum ActionLinkCodingKeys: CodingKey {
            case linkId
            case values
        }

        enum AttachmentCodingKeys: CodingKey {
            case attachment
        }

        case text(String)
        case number(String)
        case note(String)
        case actionLink(linkId: UUID, values: [String])
        case attachment(Attachment?)
        case unsupported

        var description: String {
            switch self {
            case .text: return "text"
            case .number: return "number"
            case .note: return "note"
            case .actionLink(let id, _): return "actionLink(\(id))"
            case .attachment: return "attachment"
            case .unsupported: return "unsupported"
            }
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            var allKeys = ArraySlice(container.allKeys)
            guard let onlyKey = allKeys.popFirst() else {
                log(log: "Unsupported type field was opened.", type: .debug)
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
            case .actionLink:
                let nestedContainer = try container.nestedContainer(keyedBy: ActionLinkCodingKeys.self, forKey: .actionLink)
                let linkId = try nestedContainer.decode(UUID.self, forKey: .linkId)
                let values = try nestedContainer.decode([String].self, forKey: .values)
                self = .actionLink(linkId: linkId, values: values)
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
            case .actionLink(let linkId, let values):
                var nestedContainer = container.nestedContainer(keyedBy: ActionLinkCodingKeys.self, forKey: .actionLink)
                try nestedContainer.encode(linkId, forKey: .linkId)
                try nestedContainer.encode(values, forKey: .values)
            case .attachment(let attachment):
                var nestedContainer = container.nestedContainer(keyedBy: AttachmentCodingKeys.self, forKey: .attachment)
                try nestedContainer.encodeIfPresent(attachment, forKey: .attachment)
            case .unsupported:
                throw JournalError.unexpected()
            }
        }
    }
}
