import CoreData
import SwiftUI

extension EditFieldViewModel {
    enum Kind {
        case text(InputValueViewModel)
        case number(InputValueViewModel)
        case note(InputValueViewModel)
        case actionLink(ActionLinkValue)
        case attachment(AttachmentViewModel)
        case unsupported

        @MainActor
        init(_ kind: Field.Kind, viewContext: NSManagedObjectContext) throws(JournalError) {
            switch kind {
            case .text(let text): self = .text(InputValueViewModel(value: text))
            case .number(let text): self = .number(InputValueViewModel(value: text))
            case .note(let text): self = .note(InputValueViewModel(value: text))
            case .attachment(let attachment):
                let value = AttachmentViewModel(context: viewContext, attachment: nil)
                if let attachmentId = attachment?.id {
                    let predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), attachmentId as CVarArg)
                    let fetchRequest = Attachment.makeDefaultFetchRequest([predicate])
                    value.value = try viewContext.journal.fetchFirst(fetchRequest)
                }
                self = .attachment(value)
            case .actionLink(let linkId, let variableValues):
                let link = try Self.fetchLink(viewContext, idFieldName: #keyPath(ActionLink.id), id: linkId)
                let values = variableValues.map({ variable, value in
                    let keyboard = link.keyboards[variable] ?? .default
                    return InputValueViewModel(variable: variable, value: value, keyboard: keyboard)
                })
                self = .actionLink(.init(link: link, values: values))
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchLink(_ context: NSManagedObjectContext, idFieldName: String, id: UUID) throws(JournalError) -> ActionLink {
            let predicate = NSPredicate(format: "%K == %@", idFieldName, id as CVarArg)
            let fetchRequest = ActionLink.makeDefaultFetchRequest([predicate])
            return try context.journal.fetchFirst(fetchRequest)
        }
    }
}
