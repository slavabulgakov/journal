import SwiftUI

final class Field: Identifiable, ObservableObject, Codable {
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
        case .text: kind = .text(field.text)
        case .number: kind = .number(field.text)
        case .note: kind = .note(field.text)
        case .custom(let entity): kind = .custom(fieldId: entity.id, values: field.values.map(\.text))
        case .attachment: kind = .attachment(attachmentId: field.attachment?.id)
        case .undefined: throw SourceLocationError(error: JournalError.unexpected("Cannot save `undefined` kind"))    
        }
    }
}
