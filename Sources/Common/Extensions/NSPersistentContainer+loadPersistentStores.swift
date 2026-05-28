import CoreData

extension NSPersistentContainer {
    func loadPersistentStores() {
        loadPersistentStores(completionHandler: { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
    }

    func loadPersistentStore(_ description: NSPersistentStoreDescription) throws(JournalError) {
        var error: Error?
        persistentStoreDescriptions = [description]
        loadPersistentStores(completionHandler: { _, e in
            error = e
        })
        if let error {
            throw JournalError.unexpected(originalError: error)
        }
    }
}
