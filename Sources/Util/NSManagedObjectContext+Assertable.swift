import CoreData

extension NSManagedObjectContext {
    struct Assertable {
        fileprivate let context: NSManagedObjectContext
        
        func entities<T>(_ request: NSFetchRequest<T>) -> [T] {
            do {
                return try context.fetch(request)
            } catch {
                log(error, type: .error)
                return []
            }
        }
    }

    var assertable: Assertable {
        Assertable(context: self)
    }
}
