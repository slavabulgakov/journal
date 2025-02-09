import CoreData

protocol Duplicatable: NSManagedObject {
    var id: UUID { get }
    var created: Date { get }
    var deduplicated: Date? { get }
    func reconnectRelationships(to winner: Self)
    func updateCreated(_ date: Date)
    func markAsDeduplicated()
}

extension Duplicatable {
    func deduplicate() throws {
        let fetchRequest = NSFetchRequest<Self>(entityName: try entity.name.unwrap())
        fetchRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "created", ascending: true)]
        let context = try managedObjectContext.unwrap()
        var duplicates = try JournalError.logAsUnexpectedError(context.fetch(fetchRequest))
        guard duplicates.count > 1, let index = duplicates.firstIndex(where: { $0.deduplicated == nil }) else { return }
        let winner = duplicates.remove(at: index)
        log(log: "Winner `\(try entity.name.unwrap())` with date: \(winner.created)")
        for duplicate in duplicates {
            duplicate.reconnectRelationships(to: winner)
            log(log: "Delete duplicate of `\(try entity.name.unwrap())` with id \(id)")
            duplicate.markAsDeduplicated()
        }
    }
}
