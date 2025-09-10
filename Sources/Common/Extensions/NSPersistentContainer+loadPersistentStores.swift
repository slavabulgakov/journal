import CoreData

extension NSPersistentContainer {
    func loadPersistentStores() {
        loadPersistentStores(completionHandler: { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
    }
}
