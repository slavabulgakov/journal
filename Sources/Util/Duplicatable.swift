import CoreData

protocol Duplicatable: NSManagedObject {
    var id: UUID { get }
    var created: Date { get }
    func reconnectRelationships(to winner: Self)
    func updateCreatedField(_ date: Date)
}

extension Duplicatable {
    func deduplicate() throws {
        let fetchRequest = NSFetchRequest<Self>(entityName: try entity.name.unwrap())
        fetchRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "created", ascending: false)]
        let context = try managedObjectContext.unwrap()
        var duplicates = try annotateError(context.fetch(fetchRequest))
        guard duplicates.count > 1 else { return }
        let winner = duplicates.removeFirst()
        log(log: "Winner with date: \(winner.created)")
        for duplicate in duplicates {
            duplicate.reconnectRelationships(to: winner)
            log(log: "Delete duplicate of `\(try entity.name.unwrap())` with id \(id)")
            context.delete(duplicate)
        }
    }
}
