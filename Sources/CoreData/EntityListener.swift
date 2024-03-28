import CoreData

@MainActor
protocol AnyEntityListener: AnyObject {
    func updateIfNeeded(_ entity: NSManagedObject)
    func deleteIfNeeded(_ entity: NSManagedObject)
}

@MainActor
protocol EntityListener: AnyEntityListener {
    associatedtype T: NSManagedObject
    func updated(_ entity: T)
    func deleted(_ entity: T)
}

extension EntityListener {
    func updated(_ entity: T) {}
    func deleted(_ entity: T) {}
}

extension EntityListener {
    func updateIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T else { return }
        updated(concreteEntity)
    }

    func deleteIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == entity.objectID else { return }
        deleted(concreteEntity)
    }
}
