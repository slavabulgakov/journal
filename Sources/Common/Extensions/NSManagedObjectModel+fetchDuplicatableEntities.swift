import CoreData

extension NSManagedObjectModel {
    func fetchDuplicatableEntities(context: NSManagedObjectContext, predicate: NSPredicate?) throws(JournalError) -> [any Duplicatable] {
        let allDuplicatable = entities
            .filter({ entity in
                entity.managedObjectClassName.flatMap(NSClassFromString).map({ $0 is any Duplicatable.Type }) ?? false
            })
        var allEntities = [NSFetchRequestResult]()
        for entity in allDuplicatable {
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: try entity.name.unwrap())
            request.predicate = predicate
            let result = try context.journal.fetch(request)
            allEntities.append(contentsOf: result)
        }
        return allEntities.compactMap({ $0 as? any Duplicatable })
    }
}
