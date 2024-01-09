import CoreData

extension NSManagedObjectModel {
    func fetchDuplicatableEntities(context: NSManagedObjectContext, predicate: NSPredicate?) throws -> [any Duplicatable] {
        let allDuplicatable = entities
            .filter({ entity in
                entity.managedObjectClassName.flatMap(NSClassFromString).map({ $0 is any Duplicatable.Type }) ?? false
            })
        return try allDuplicatable
            .flatMap({ entity in
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: try entity.name.unwrap())
                request.predicate = predicate
                return try context.fetch(request)
            })
            .compactMap({ $0 as? any Duplicatable })
    }
}
