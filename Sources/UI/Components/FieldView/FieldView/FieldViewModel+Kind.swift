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

        init(_ kind: Field.Kind, context: NSManagedObjectContext) {
            switch kind {
            case .text(let string):
                self = .text(string)
            case .number(let string):
                self = .number(string)
            case .note(let string):
                self = .note(string)
            case .actionLink(let linkId, let variableValues):
                let fetcher = ValueFetcher<ActionLink>({ try Self.fetchActionLink(context, id: linkId) })
                self = .actionLink(linkId: linkId, link: fetcher, variableValues: variableValues)
            case .attachment(let a):
                let attachment = ValueFetcher<Attachment?>({ try a.map({ try Self.fetchAttachment(context, id: $0.id) }) })
                self = .attachment(fileName: a?.fileName, attachment: attachment)
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchActionLink(_ context: NSManagedObjectContext, id: UUID) throws -> ActionLink {
            let fetchRequest = ActionLink.makeDefaultFetchRequest()
            fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(ActionLink.id), id as CVarArg)
            return try JournalError.logAsUnexpectedError(context.fetch(fetchRequest)).first.unwrap()
        }

        private static func fetchAttachment(_ context: NSManagedObjectContext, id: UUID) throws -> Attachment {
            let fetchRequest = Attachment.makeDefaultFetchRequest()
            fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), id as CVarArg)
            return try JournalError.logAsUnexpectedError(context.fetch(fetchRequest)).first.unwrap()
        }
    }
}
