import SwiftUI

struct Field: Codable {
    let id: UUID
    let title: String
    let kind: Kind

    enum Kind: CustomStringConvertible, Codable, Hashable {
        struct Attachment: Codable, Hashable {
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
            case name
            case variableValues
        }

        enum AttachmentCodingKeys: CodingKey {
            case attachment
        }

        case text(String)
        case number(String)
        case note(String)
        case actionLink(name: String, variableValues: [String: String])
        case attachment(Attachment?)
        case unsupported

        var description: String {
            switch self {
            case .text(let string), .number(let string), .note(let string):
                string
            case .actionLink(_, let variableValues):
                variableValues.map { variable, value in "\(variable): \(value)" }.joined(separator: ", ")
            case .attachment(let attachment):
                attachment?.fileName ?? ""
            case .unsupported:
                ""
            }
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            var allKeys = ArraySlice(container.allKeys)
            guard let onlyKey = allKeys.popFirst() else {
                log(log: "Unsupported type field was opened.")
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
                let name = try nestedContainer.decode(String.self, forKey: .name)
                let variableValues = try nestedContainer.decode([String: String].self, forKey: .variableValues)
                self = .actionLink(name: name, variableValues: variableValues)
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
            case .actionLink(let name, let variableValues):
                var nestedContainer = container.nestedContainer(keyedBy: ActionLinkCodingKeys.self, forKey: .actionLink)
                try nestedContainer.encode(name, forKey: .name)
                try nestedContainer.encode(variableValues, forKey: .variableValues)
            case .attachment(let attachment):
                var nestedContainer = container.nestedContainer(keyedBy: AttachmentCodingKeys.self, forKey: .attachment)
                try nestedContainer.encodeIfPresent(attachment, forKey: .attachment)
            case .unsupported:
                throw JournalError.unexpected()
            }
        }
    }
}
