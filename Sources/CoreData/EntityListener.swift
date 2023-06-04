import CoreData

protocol AnyEntityListener: AnyObject {
    func updateIfNeeded(_ entity: NSManagedObject)
    func deleteIfNeeded(_ entity: NSManagedObject)
}

protocol EntityListener: AnyEntityListener {
    associatedtype T: NSManagedObject
    var entity: T { get }
    func updated(_ entity: T)
    func deleted(_ entity: T)
}

extension EntityListener {
    func updated(_ entity: T) {}
    func deleted(_ entity: T) {}
}

extension EntityListener {
    func updateIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == entity.objectID else { return }
        updated(concreteEntity)
    }

    func deleteIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == entity.objectID else { return }
        deleted(concreteEntity)
    }
}
