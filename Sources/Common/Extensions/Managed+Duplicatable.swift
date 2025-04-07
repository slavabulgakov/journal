import CoreData

extension Managed where Self: Duplicatable {
    static var defaultPredicate: NSPredicate? {
        nonDuplicate
    }

    static func findOrFetch(in context: NSManagedObjectContext, id: UUID) throws(JournalError) -> Self? {
        let predicate = NSCompoundPredicate(type: .and, subpredicates: [
            nonDuplicate,
            NSPredicate(format: "id == %@", id as CVarArg)
        ])
        return try findOrFetch(in: context, matching: predicate)
    }

    private static var nonDuplicate: NSPredicate {
        .init(format: "\(Constants.deduplicatedFieldName) == nil")
    }
}
