import CoreData
import SwiftUI

enum FullKind: CustomStringConvertible, Identifiable {
    final class ActionLinkValue: Identifiable {
        @Binding var text: String
        let keyboard: UIKeyboardType
        let id = UUID()
        private var index: Int
        init(index: Int = 0, text: String, keyboard: UIKeyboardType = .default) {
            _text = .constant(text)
            self.index = index
            self.keyboard = keyboard
        }
    }

    final class AttachmentValue {
        var attachment: Attachment?

        init(attachment: Attachment?) {
            self.attachment = attachment
        }
    }

    case text(ActionLinkValue)
    case number(ActionLinkValue)
    case note(ActionLinkValue)
    case custom(link: Field, values: [ActionLinkValue])
    case attachment(AttachmentValue)
    case undefined

    init(_ kind: Kind, context: NSManagedObjectContext) throws {
        switch kind {
        case .text(let text): self = .text(ActionLinkValue(text: text))
        case .number(let text): self = .number(ActionLinkValue(text: text))
        case .note(let text): self = .note(ActionLinkValue(text: text))
        case .attachment(let attachmentId):
            let value = AttachmentValue(attachment: nil)
            if let attachmentId = attachmentId {
                let fetchRequest = Attachment.makeSortedUndeletedFetchRequest()
                fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), attachmentId as CVarArg)
                let entities = try context.fetch(fetchRequest)
                value.attachment = try entities.first.unwrap()
            }
            self = .attachment(value)
        case .custom(let linkId, let values):
            let link = try Self.fetchLink(context, idFieldName: #keyPath(Field.id), id: linkId)
            let values = values.enumerated().map({ index, value in
                let keyboard = link.keyboards[index] ?? .default
                let k: UIKeyboardType
                switch keyboard {
                case .default:
                    k = .default
                case .url:
                    k = .URL
                case .email:
                    k = .emailAddress
                }
                return ActionLinkValue(index: index, text: value, keyboard: k)
            })
            self = .custom(link: link, values: values)
        }
    }
    
    private static func fetchLink(_ context: NSManagedObjectContext, idFieldName: String, id: UUID) throws -> Field {
        let fetchRequest = Field.sortedFetchRequest
        fetchRequest.predicate = NSPredicate(format: "%K == %@", idFieldName, id as CVarArg)
        return try context.fetch(fetchRequest).first.unwrap()
    }

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .note: return "note"
        case .custom(let entity, _): return entity.id.uuidString
        case .attachment: return "attachment"
        case .undefined: return "undefined"
        }
    }

    var id: String { description }
}
