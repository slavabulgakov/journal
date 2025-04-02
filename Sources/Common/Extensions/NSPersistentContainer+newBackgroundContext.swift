import CoreData

extension NSPersistentContainer {
    func newBackgroundContext(with transactionAuthor: TransactionAuthor) -> NSManagedObjectContext {
        let context = newBackgroundContext()
        context.transactionAuthor = transactionAuthor.rawValue
        return context
    }
}
