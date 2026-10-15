import CoreData

protocol Duplicatable: NSManagedObject {
    var id: UUID { get }
    var created: Date { get }
    // periphery:ignore
    var deduplicated: Date? { get }
    // periphery:ignore
    var permanentlyDeleted: Date? { get }
    var isSystemPrefilled: Bool { get }
    func reconnectRelationships(to winner: Self)
    func updateCreated(_ date: Date)
    func markAsDeduplicated()
    func markAsPermanentlyDeleted()
    func markAsSystemPrefilled()
}

extension Duplicatable {
    func deduplicate(_ backgroundContext: NSManagedObjectContext) throws(JournalError) {
        let entityName = try entity.name.unwrap()
        let fetchRequest = NSFetchRequest<Self>(entityName: entityName)
        fetchRequest.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "%K == %@", Constants.DuplicatableFieldNames.id, id as CVarArg),
            NSPredicate(format: "%K == nil", Constants.DuplicatableFieldNames.deduplicated),
        ])
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "created", ascending: true)]
        var duplicates = try backgroundContext.journal.fetch(fetchRequest)
        guard duplicates.count > 1 else { return }
        let winner = duplicates.removeFirst()
        log(log: "Winner `\(entityName)` with date: \(winner.created)")
        for duplicate in duplicates {
            duplicate.reconnectRelationships(to: winner)
            log(log: "Delete duplicate of `\(entityName)` with id \(id)")
            duplicate.markAsDeduplicated()
        }
    }

    func delete(in context: NSManagedObjectContext) {
        if isSystemPrefilled {
            markAsPermanentlyDeleted()
        } else {
            context.delete(self)
        }
    }
}

extension Constants {
    enum DuplicatableFieldNames {
        static let deduplicated = "deduplicated"
        static let permanentlyDeleted = "permanentlyDeleted"
        static let id = "id"
    }
}
