import CoreData

extension NSManagedObjectContext {
    func entity<T>(_ request: NSFetchRequest<T>) -> T? {
        let entities = self.entities(request)
        assert(entities.count < 2)
        return entities.first
    }

    func entities<T>(_ request: NSFetchRequest<T>) -> [T] {
        do {
            return try fetch(request)
        } catch {
            log(error, type: .error)
            return []
        }
    }
}
