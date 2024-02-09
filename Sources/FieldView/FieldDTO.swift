import SwiftUI

final class FieldDTO: Codable {
    var id: UUID
    var title: String
    var kind: Kind

    init(id: UUID, title: String, kind: Kind) {
        self.id = id
        self.title = title
        self.kind = kind
    }

    init(_ field: FieldViewModel) throws {
        id = field.id
        title = field.title
        switch field.kind {
        case .text(let value): kind = .text(value.text)
        case .number(let value): kind = .number(value.text)
        case .note(let value): kind = .note(value.text)
        case .custom(let entity, let values): kind = .custom(fieldId: entity.id, values: values.map(\.text))
        case .attachment(let value): kind = .attachment(attachmentId: value.attachment?.id)
        case .undefined: throw SourceLocationError(error: JournalError.unexpected("Cannot save `undefined` kind"))    
        }
    }

    init(_ field: ViewField) throws {
        id = field.id
        title = field.title
        switch field.content {
        case .text(let string):
            kind = .text(string)
        case .number(let string):
            kind = .number(string)
        case .note(let string):
            kind = .note(string)
        case .actionLink(let fieldId, _, let values):
            kind = .custom(fieldId: fieldId, values: values)
        case .attachment(let attachmentId, _):
            kind = .attachment(attachmentId: attachmentId)
        }
    }

    static func makeFields(from data: Data) -> [FieldDTO] {
        do {
            return try JSONDecoder().decode([FieldDTO].self, from: data)
        } catch {
            assertionFailure()
            return []
        }
    }
}
