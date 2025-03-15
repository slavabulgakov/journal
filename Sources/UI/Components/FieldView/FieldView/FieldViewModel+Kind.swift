import Foundation
import CoreData

extension FieldViewModel {
    enum Kind {
        case text(String)
        case number(String)
        case note(String)
        case actionLink(linkId: UUID, link: ValueFetcher<ActionLink>, variableValues: [String: String])
        case attachment(fileName: String?, attachment: ValueFetcher<Attachment?>)
        case unsupported

        init(_ kind: Field.Kind, viewContext: NSManagedObjectContext) {
            switch kind {
            case .text(let string):
                self = .text(string)
            case .number(let string):
                self = .number(string)
            case .note(let string):
                self = .note(string)
            case .actionLink(let linkId, let variableValues):
                let fetcher = ValueFetcher<ActionLink>({ () throws(JournalError) in
                    try Self.fetchActionLink(viewContext, id: linkId)
                })
                self = .actionLink(linkId: linkId, link: fetcher, variableValues: variableValues)
            case .attachment(let a):
                let attachment = ValueFetcher<Attachment?>({ () throws(JournalError) in
                    if let a {
                        try Self.fetchAttachment(viewContext, id: a.id)
                    } else {
                        nil
                    }
                })
                self = .attachment(fileName: a?.fileName, attachment: attachment)
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchActionLink(_ context: NSManagedObjectContext, id: UUID) throws(JournalError) -> ActionLink {
            let fetchRequest = ActionLink.makeDefaultFetchRequest()
            fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(ActionLink.id), id as CVarArg)
            return try context.journal.fetch(fetchRequest).first.unwrap()
        }

        private static func fetchAttachment(_ context: NSManagedObjectContext, id: UUID) throws(JournalError) -> Attachment {
            let fetchRequest = Attachment.makeDefaultFetchRequest()
            fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), id as CVarArg)
            return try context.journal.fetch(fetchRequest).first.unwrap()
        }
    }
}
