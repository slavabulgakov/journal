import CoreData

protocol Listener: AnyObject {
    func updateIfNeeded(_ entity: NSManagedObject)
    func deleteIfNeeded(_ entity: NSManagedObject)
}

protocol ConcreteListener: Listener {
    associatedtype T: NSManagedObject
    var entity: T { get }
    func updated(_ entity: T)
    func deleted(_ entity: T)
}

extension ConcreteListener {
    func updated(_ entity: T) {}
    func deleted(_ entity: T) {}
}

extension ConcreteListener {
    func updateIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == entity.objectID else { return }
        updated(concreteEntity)
    }

    func deleteIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == entity.objectID else { return }
        deleted(concreteEntity)
    }
}
