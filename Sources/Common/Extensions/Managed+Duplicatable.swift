import CoreData

extension Managed where Self: Duplicatable {
    static var defaultPredicate: NSPredicate? {
        active
    }

    static func findOrFetch(in context: NSManagedObjectContext, id: UUID) throws(JournalError) -> Self? {
        let predicate = NSCompoundPredicate(type: .and, subpredicates: [
            active,
            NSPredicate(format: "%K == %@", Constants.DuplicatableFieldNames.id, id as CVarArg)
        ])
        return try findOrFetch(in: context, matching: predicate)
    }

    private static var active: NSPredicate {
        NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "\(Constants.DuplicatableFieldNames.deduplicated) == nil"),
            NSPredicate(format: "\(Constants.DuplicatableFieldNames.permanentlyDeleted) == nil"),
        ])
    }
}
