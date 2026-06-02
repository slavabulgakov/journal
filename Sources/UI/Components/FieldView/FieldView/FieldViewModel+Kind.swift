import Foundation
import CoreData

extension FieldViewModel {
    enum Kind {
        struct AttachmentMetadata {
            let id: UUID
            let fileName: String
        }

        case text(String)
        case phoneNumber(String, customFieldDefinition: ValueFetcher<CustomFieldDefinition?>)
        case customFieldDefinition(name: String, customFieldDefinition: ValueFetcher<CustomFieldDefinition?>, variableValues: [String: String])
        case attachment(metadata: AttachmentMetadata?, attachment: ValueFetcher<Attachment?>)
        case unsupported

        init(_ kind: Field.Kind, viewContext: NSManagedObjectContext) {
            switch kind {
            case .text(let string):
                self = .text(string)
            case .phoneNumber(let phoneNumber):
                let fetcher = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
                    try Self.fetchCustomFieldDefinition(viewContext, name: CustomFieldDefinition.phoneNumberName)
                })
                self = .phoneNumber(phoneNumber, customFieldDefinition: fetcher)
            case .customFieldDefinition(let name, let variableValues):
                let fetcher = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
                    try Self.fetchCustomFieldDefinition(viewContext, name: name)
                })
                self = .customFieldDefinition(name: name, customFieldDefinition: fetcher, variableValues: variableValues)
            case .attachment(let a):
                let attachment = ValueFetcher<Attachment?>({ () throws(JournalError) in
                    if let a {
                        try Self.fetchAttachment(viewContext, id: a.id)
                    } else {
                        nil
                    }
                })
                self = .attachment(metadata: a.map({ .init(id: $0.id, fileName: $0.fileName) }), attachment: attachment)
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchCustomFieldDefinition(_ context: NSManagedObjectContext, name: String) throws(JournalError) -> CustomFieldDefinition? {
            let predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldDefinition.normalizedName), name.normalized)
            let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest([predicate])
            return try context.journal.fetch(fetchRequest).first
        }

        private static func fetchAttachment(_ context: NSManagedObjectContext, id: UUID) throws(JournalError) -> Attachment {
            try Attachment.findOrFetch(in: context, id: id).unwrap()
        }
    }
}
