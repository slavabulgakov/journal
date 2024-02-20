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

    init(_ field: EditFieldViewModel) throws {
        id = field.id
        title = field.title
        switch field.kind {
        case .text(let value): kind = .text(value.value)
        case .number(let value): kind = .number(value.value)
        case .note(let value): kind = .note(value.value)
        case .actionLink(let link): kind = .actionLink(linkId: link.link.id, values: link.values.map(\.value))
        case .attachment(let value): kind = .attachment(value.value.map({ Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
        case .unsupported: throw JournalError.unexpected(localizedDescription: "Cannot save the field with unsupported type.")
        }
    }
}
