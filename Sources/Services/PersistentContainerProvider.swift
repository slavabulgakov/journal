import CoreData

final class PersistentContainerProvider {
    private let fileManager: JournalFileManager
    private let isCloudKitSyncDisabled: Bool
    private let currentAuthor: TransactionAuthor

    init(_ fileManager: JournalFileManager, currentAuthor: TransactionAuthor) {
        self.fileManager = fileManager
        isCloudKitSyncDisabled = fileManager.isCloudKitSyncDisabled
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
        try container.loadPersistentStore(description)
        let backgroundContext = container.newBackgroundContext(with: currentAuthor)
        try backgroundContext.journal.performAndWait { () throws(JournalError) in
            let duplicatableEntities = try container.managedObjectModel.fetchDuplicatableEntities(context: backgroundContext, predicate: nil)
            let now = Date.now
            for entity in duplicatableEntities {
                entity.updateCreated(now)
                entity.markAsSystemPrefilled()
            }
            try backgroundContext.journal.save()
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
        container.loadPersistentStores()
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

    static let inMemoryPersistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: Constants.dbName)
        container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data error: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
}
