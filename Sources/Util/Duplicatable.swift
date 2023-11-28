import CoreData

protocol Duplicatable: NSManagedObject {
    var id: UUID { get }
    func reconnectRelationships(to winner: Self)
}

extension Duplicatable {
    func deduplicate() throws {
        let fetchRequest = NSFetchRequest<Self>(entityName: try annotateError(entity.name.unwrap()) )
        fetchRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        let context = try annotateError(managedObjectContext.unwrap())
        var duplicates = try annotateError(context.fetch(fetchRequest))
        guard duplicates.count > 1 else { return }
        let winner = duplicates.removeFirst()
        for duplicate in duplicates {
            duplicate.reconnectRelationships(to: winner)
            log(log: "Delete duplicate of `\(entity.name!)` with id \(id)")
            context.delete(duplicate)
        }
    }
}
