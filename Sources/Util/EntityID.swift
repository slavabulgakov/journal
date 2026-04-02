import CoreData

struct EntityID<T: NSManagedObject>: Sendable, Hashable {
    let id: NSManagedObjectID

    init(_ entity: T) {
        id = entity.objectID
    }

    func object(from context: NSManagedObjectContext) -> T {
        do {
            let object = try context.existingObject(with: id)
            guard let typedObject = object as? T else {
                preconditionFailure("EntityID: expected object of type \(T.self) for id \(id), got \(type(of: object))")
            }
            return typedObject
        } catch {
            preconditionFailure("EntityID: failed to retrieve existing object for id \(id): \(error)")
        }
    }
}
