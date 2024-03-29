import CoreData

@MainActor
protocol EntityListener: AnyObject {
    associatedtype T: NSManagedObject
    var entity: T? { get }
    func updated(_ entity: T)
    func deleted()
}

extension EntityListener {
    func updateIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == self.entity?.objectID else { return }
        updated(concreteEntity)
    }

    func deleteIfNeeded(_ entity: NSManagedObject) {
        guard let concreteEntity = entity as? T, concreteEntity.objectID == self.entity?.objectID else { return }
        deleted()
    }
}
