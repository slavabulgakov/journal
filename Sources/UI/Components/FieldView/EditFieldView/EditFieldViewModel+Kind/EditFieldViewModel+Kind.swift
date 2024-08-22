import CoreData
import SwiftUI

extension EditFieldViewModel {
    enum Kind: CustomStringConvertible, Hashable {
        case text(InputValueViewModel)
        case number(InputValueViewModel)
        case note(InputValueViewModel)
        case actionLink(ActionLinkValue)
        case attachment(AttachmentViewModel)
        case unsupported

        @MainActor
        init(_ kind: Field.Kind, context: NSManagedObjectContext) throws {
            switch kind {
            case .text(let text): self = .text(InputValueViewModel(value: text))
            case .number(let text): self = .number(InputValueViewModel(value: text))
            case .note(let text): self = .note(InputValueViewModel(value: text))
            case .attachment(let attachment):
                let value = AttachmentViewModel(context: context, attachment: nil)
                if let attachmentId = attachment?.id {
                    let fetchRequest = Attachment.makeDefaultFetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), attachmentId as CVarArg)
                    let entities = try context.fetch(fetchRequest)
                    value.value = try entities.first.unwrap()
                }
                self = .attachment(value)
            case .actionLink(let linkId, let variableValues):
                let link = try Self.fetchLink(context, idFieldName: #keyPath(ActionLink.id), id: linkId)
                let values = variableValues.map({ variable, value in
                    let keyboard = link.keyboards[variable] ?? .default
                    return InputValueViewModel(variable: variable, value: value, keyboard: keyboard)
                })
                self = .actionLink(.init(link: link, values: values))
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchLink(_ context: NSManagedObjectContext, idFieldName: String, id: UUID) throws -> ActionLink {
            let fetchRequest = ActionLink.makeDefaultFetchRequest()
            fetchRequest.predicate = NSPredicate(format: "%K == %@", idFieldName, id as CVarArg)
            return try context.fetch(fetchRequest).first.unwrap()
        }

        var description: String {
            switch self {
            case .text: return "Text"
            case .number: return "Number"
            case .note: return "Note"
            case .actionLink(let link): return link.link.name
            case .attachment: return "Attachment"
            case .unsupported: return "Unsupported type"
            }
        }

        static func == (lhs: Kind, rhs: Kind) -> Bool {
            switch (lhs, rhs) {
            case (.text, .text), (.number, .number), (.note, .note), (.attachment, .attachment), (.unsupported, .unsupported): true
            case (.actionLink(let leftLink), .actionLink(let rightLink)):
                leftLink.link.id == rightLink.link.id
            default: false
            }
        }

        func hash(into hasher: inout Hasher) {
            switch self {
            case .text: return hasher.combine("text")
            case .number: return hasher.combine("number")
            case .note: return hasher.combine("note")
            case .actionLink(let link): return hasher.combine(link.link.id)
            case .attachment: return hasher.combine("attachment")
            case .unsupported: return hasher.combine("unsupported")
            }
        }
    }
}
