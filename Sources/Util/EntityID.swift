import CoreData

struct EntityID<T: NSManagedObject>: Sendable, Hashable {
    var id: NSManagedObjectID

    init(_ entity: T) {
        id = entity.objectID
    }

    func object(from context: NSManagedObjectContext) -> T {
        context.object(with: id) as! T
    }
}
