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
        case customFieldDefinition(identifier: String, name: String, customFieldDefinition: ValueFetcher<CustomFieldDefinition?>, variableValues: [String: String])
        case attachment(metadata: AttachmentMetadata?, attachment: ValueFetcher<Attachment?>)
        case location(lat: String, lon: String, customFieldDefinition: ValueFetcher<CustomFieldDefinition?>)
        case unsupported

        init(_ kind: Field.Kind, viewContext: NSManagedObjectContext) {
            switch kind {
            case .text(let string):
                self = .text(string)
            case .phoneNumber(let phoneNumber):
                let fetcher = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
                    try Self.fetchCustomFieldDefinition(viewContext, identifier: CustomFieldDefinition.phoneNumberIdentifier)
                })
                self = .phoneNumber(phoneNumber, customFieldDefinition: fetcher)
            case .customFieldDefinition(let identifier, let name, let variableValues):
                let fetcher = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
                    try Self.fetchCustomFieldDefinition(viewContext, identifier: identifier)
                })
                self = .customFieldDefinition(identifier: identifier, name: name, customFieldDefinition: fetcher, variableValues: variableValues)
            case .attachment(let a):
                let attachment = ValueFetcher<Attachment?>({ () throws(JournalError) in
                    if let a {
                        try Self.fetchAttachment(viewContext, id: a.id)
                    } else {
                        nil
                    }
                })
                self = .attachment(metadata: a.map({ .init(id: $0.id, fileName: $0.fileName) }), attachment: attachment)
            case .location(let lat, let lon):
                let fetcher = ValueFetcher<CustomFieldDefinition?>({ () throws(JournalError) in
                    try Self.fetchCustomFieldDefinition(viewContext, identifier: "location")
                })
                self = .location(lat: lat, lon: lon, customFieldDefinition: fetcher)
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchCustomFieldDefinition(_ context: NSManagedObjectContext, identifier: String) throws(JournalError) -> CustomFieldDefinition? {
            let predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldDefinition.identifier), identifier)
            let fetchRequest = CustomFieldDefinition.makeDefaultFetchRequest([predicate])
            return try context.journal.fetch(fetchRequest).first
        }

        private static func fetchAttachment(_ context: NSManagedObjectContext, id: UUID) throws(JournalError) -> Attachment {
            try Attachment.findOrFetch(in: context, id: id).unwrap()
        }
    }
}
