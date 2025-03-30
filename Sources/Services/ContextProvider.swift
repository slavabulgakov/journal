import CoreData

struct ContextProvider {
    private let currentAuthor: TransactionAuthor
    private let persistentContainer: NSPersistentContainer
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }

    init(currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
    }

    func makeNewBackgroundContext() -> NSManagedObjectContext {
        persistentContainer.newBackgroundContext(with: currentAuthor)
    }
}
