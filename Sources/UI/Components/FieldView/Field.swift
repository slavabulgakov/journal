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
            case phoneNumber
            case customFieldDefinition
            case attachment
            case location
        }

        enum TextCodingKeys: CodingKey {
            case text
        }

        enum CustomFieldDefinitionCodingKeys: CodingKey {
            case identifier
            case name
            case variableValues
        }

        enum PhoneNumberCodingKeys: CodingKey {
            case phoneNumber
        }

        enum AttachmentCodingKeys: CodingKey {
            case attachment
        }

        enum LocationCodingKeys: CodingKey {
            case lat
            case lon
        }

        case text(String)
        case phoneNumber(String)
        case customFieldDefinition(identifier: String, name: String, variableValues: [String: String])
        case attachment(Attachment?)
        case location(lat: String, lon: String)
        case unsupported

        var description: String {
            switch self {
            case .text(let string):
                string
            case .phoneNumber(let phoneNumber):
                phoneNumber
            case .customFieldDefinition(_, _, let variableValues):
                variableValues.map { variable, value in "\(variable): \(value)" }.joined(separator: ", ")
            case .attachment(let attachment):
                attachment?.fileName ?? ""
            case .location(let lat, let lon):
                "\(lat), \(lon)"
            case .unsupported:
                ""
            }
        }

        var isEmpty: Bool {
            switch self {
            case .text(let text), .phoneNumber(let text):
                text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            case .customFieldDefinition(_, _, let values):
                values.values.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            case .attachment(let attachment):
                attachment == nil
            case .location(let lat, let lon):
                lat.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    && lon.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            case .unsupported:
                false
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
            case .phoneNumber:
                let nestedContainer = try container.nestedContainer(keyedBy: PhoneNumberCodingKeys.self, forKey: .phoneNumber)
                self = .phoneNumber(try nestedContainer.decode(String.self, forKey: .phoneNumber))
            case .customFieldDefinition:
                let nestedContainer = try container.nestedContainer(keyedBy: CustomFieldDefinitionCodingKeys.self, forKey: .customFieldDefinition)
                let identifier = try nestedContainer.decode(String.self, forKey: .identifier)
                let name = try nestedContainer.decode(String.self, forKey: .name)
                let variableValues = try nestedContainer.decode([String: String].self, forKey: .variableValues)
                self = .customFieldDefinition(identifier: identifier, name: name, variableValues: variableValues)
            case .attachment:
                let nestedContainer = try container.nestedContainer(keyedBy: AttachmentCodingKeys.self, forKey: .attachment)
                self = .attachment(try nestedContainer.decodeIfPresent(Attachment.self, forKey: .attachment))
            case .location:
                let nestedContainer = try container.nestedContainer(keyedBy: LocationCodingKeys.self, forKey: .location)
                self = .location(
                    lat: try nestedContainer.decode(String.self, forKey: .lat),
                    lon: try nestedContainer.decode(String.self, forKey: .lon)
                )
            }
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .text(let value):
                var nestedContainer = container.nestedContainer(keyedBy: TextCodingKeys.self, forKey: .text)
                try nestedContainer.encode(value, forKey: .text)
            case .phoneNumber(let value):
                var nestedContainer = container.nestedContainer(keyedBy: PhoneNumberCodingKeys.self, forKey: .phoneNumber)
                try nestedContainer.encode(value, forKey: .phoneNumber)
            case .customFieldDefinition(let identifier, let name, let variableValues):
                var nestedContainer = container.nestedContainer(keyedBy: CustomFieldDefinitionCodingKeys.self, forKey: .customFieldDefinition)
                try nestedContainer.encode(identifier, forKey: .identifier)
                try nestedContainer.encode(name, forKey: .name)
                try nestedContainer.encode(variableValues, forKey: .variableValues)
            case .attachment(let attachment):
                var nestedContainer = container.nestedContainer(keyedBy: AttachmentCodingKeys.self, forKey: .attachment)
                try nestedContainer.encodeIfPresent(attachment, forKey: .attachment)
            case .location(let lat, let lon):
                var nestedContainer = container.nestedContainer(keyedBy: LocationCodingKeys.self, forKey: .location)
                try nestedContainer.encode(lat, forKey: .lat)
                try nestedContainer.encode(lon, forKey: .lon)
            case .unsupported:
                throw JournalError.unexpected()
            }
        }

    }
}
