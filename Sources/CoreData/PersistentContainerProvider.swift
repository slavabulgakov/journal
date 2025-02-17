import CoreData

final class PersistentContainerProvider {
    private let fileManager: CoreData.FileManager
    private let isCloudKitSyncDisabled: Bool
    
    init(_ fileManager: CoreData.FileManager, isCloudKitSyncDisabled: Bool) {
        self.fileManager = fileManager
        self.isCloudKitSyncDisabled = isCloudKitSyncDisabled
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
        let context = container.newBackgroundContext()
        try context.journal.performAndWait { () throws(JournalError) in
            let duplicatableEntities = try container.managedObjectModel.fetchDuplicatableEntities(context: context, predicate: nil)
            let now = Date.now
            for entity in duplicatableEntities {
                entity.updateCreated(now)
            }
            if context.hasChanges {
                try context.journal.save()
                log(log: "Created fields have updated")
            }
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
        return container
    }
    
    private func makePersistentStoreDescription() -> NSPersistentStoreDescription {
        let storeURL = fileManager.makeStoreURL()
        let description = NSPersistentStoreDescription(url: storeURL)
        if !isCloudKitSyncDisabled {
            description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: Constants.cloudKitContainerIdentifier)
            description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        }
        return description
    }
}
