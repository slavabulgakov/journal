import CoreData

final class PersistentContainerProvider {
    private let fileManager: CoreData.FileManager
    private let isCloudKitSyncDisabled: Bool
    private let currentAuthor: TransactionAuthor

    init(_ fileManager: CoreData.FileManager, isCloudKitSyncDisabled: Bool, currentAuthor: TransactionAuthor) {
        self.fileManager = fileManager
        self.isCloudKitSyncDisabled = isCloudKitSyncDisabled
        self.currentAuthor = currentAuthor
    }
    
    func setupDefaultDBIfNeeded() {
        guard !Constants.isSettingUpDefaultDBDisabled, !fileManager.dbExist else { return }
        do throws(JournalError) {
            try fileManager.pasteDefaultDB()
            try updateCreatedFields()
        } catch {
            log(error)
        }
    }
    
    private func updateCreatedFields() throws(JournalError) {
        let container = NSPersistentContainer(name: Constants.dbName)
        let description = NSPersistentStoreDescription(url: fileManager.makeStoreURL())
        container.persistentStoreDescriptions = [description]
        container.loadPersistentStores(completionHandler: { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        let context = container.newBackgroundContext(with: currentAuthor)
        try context.journal.performAndWait { () throws(JournalError) in
            let duplicatableEntities = try container.managedObjectModel.fetchDuplicatableEntities(context: context, predicate: nil)
            let now = Date.now
            for entity in duplicatableEntities {
                entity.updateCreated(now)
            }
            try context.journal.saveIfNeeded()
        }
    }
    
    func makePersistentContainer() -> NSPersistentContainer {
        let container: NSPersistentContainer
        if isCloudKitSyncDisabled {
            container = NSPersistentContainer(name: Constants.dbName)
        } else {
            container = NSPersistentCloudKitContainer(name: Constants.dbName)
        }
        container.persistentStoreDescriptions = [makePersistentStoreDescription()]
        container.loadPersistentStores(completionHandler: { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.transactionAuthor = currentAuthor.rawValue
        return container
    }
    
    private func makePersistentStoreDescription() -> NSPersistentStoreDescription {
        let storeURL = fileManager.makeStoreURL()
        let description = NSPersistentStoreDescription(url: storeURL)
        description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        if !isCloudKitSyncDisabled {
            description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: Constants.cloudKitContainerIdentifier)
        }
        return description
    }
}
