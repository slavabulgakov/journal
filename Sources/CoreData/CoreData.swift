import CoreData
import Combine
import CloudKit

final class CoreData {
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }
    private let lastHistoryTokenKey = "last_history_token"
    private let appTransactionAuthorName = "app"
    private let defaults = UserDefaults.appGroup
    private var listeners = [RefBox<(AnyEntityListener)?>]()
    private lazy var persistentContainer: NSPersistentContainer = {
        makePersistentContainer()
    }()
    private lazy var lastHistoryToken: NSPersistentHistoryToken? = loadLastHistoryToken() {
        didSet {
            saveLastHistoryToken()
        }
    }
    private let fileManager = FileManager.default

    init() {
        viewContext.automaticallyMergesChangesFromParent = true
        
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        NotificationCenter.default.addObserver(forName: .NSPersistentStoreRemoteChange, object: nil, queue: queue) { [weak self] _ in
            self?.fetchPersistentHistory()
        }
        
        NotificationCenter.default.addObserver(forName: .NSManagedObjectContextObjectsDidChange, object: viewContext, queue: nil) { [weak self] notification in
            guard let self = self else { return }
            let listeners = self.listeners.compactMap(\.value)
            let updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            let refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
            let updatedAndRefreshed = updated.union(refreshed)
            for managedObject in updatedAndRefreshed {
                for listener in listeners {
                    listener.updateIfNeeded(managedObject)
                }
            }

            let deleted = notification.userInfo?[NSDeletedObjectsKey] as? Set<NSManagedObject> ?? []
            for managedObject in deleted {
                for listener in listeners {
                    listener.deleteIfNeeded(managedObject)
                }
            }
        }
        
        NotificationCenter.default.addObserver(forName: NSPersistentCloudKitContainer.eventChangedNotification, object: persistentContainer, queue: nil) { [weak self] notification in
            self?.cloudKitContainerEventChanged(notification)
        }
    }
    
    private func cloudKitContainerEventChanged(_ notification: Notification) {
        guard let value = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey],
              let event = value as? NSPersistentCloudKitContainer.Event,
              event.succeeded else {
            return
        }
        if let endDate = event.endDate {
            switch event.type {
            case .export:
                defaults.set(endDate, forKey: Constants.cloudKitLastExportDateKey)
            case .import:
                defaults.set(endDate, forKey: Constants.cloudKitLastImportDateKey)
            default:
                return
            }
        }
        guard let date = defaults.value(forKey: Constants.lastRemoveDeduplicatedRecordsDateKey) as? Date,
           Date.now.timeIntervalSince(date) >= Constants.removeDeduplicatedRecordsInterval else {
            return
        }
        if let lastExportDate = defaults.value(forKey: Constants.cloudKitLastExportDateKey) as? Date,
           let lastImportDate = defaults.value(forKey: Constants.cloudKitLastImportDateKey) as? Date {
            let earlierDate = min(lastExportDate, lastImportDate)
            let beforeDate = Date(timeInterval: -Constants.removeDeduplicatedRecordsInterval, since: earlierDate)
            let taskContext = newTaskContext()
            taskContext.perform {
                do {
                    try self.removeDeduplicatedRecords(before: beforeDate, context: taskContext)
                } catch {
                    log(log: "\(error)")
                }
            }
            defaults.set(Date.now, forKey: Constants.lastRemoveDeduplicatedRecordsDateKey)
        }
    }
    
    private func removeDeduplicatedRecords(before date: Date, context: NSManagedObjectContext) throws {
        let predicate = NSPredicate(format: "deletedDate != nil AND deletedDate < %@", date as CVarArg)
        let duplicatableEntities = try fetchDuplicatableEntities(persistentContainer.managedObjectModel.entities, context: context, predicate: predicate)
        duplicatableEntities.forEach(context.delete)
        if context.hasChanges {
            try context.save()
        }
        log(log: "Removed \(duplicatableEntities.count) duplicates")
    }
    
    var isCloudKitSyncDisabled: Bool {
        Constants.isCloudKitSyncDisabledByProcessArgument || 
        defaults.bool(forKey: Constants.isCloudKitSyncDisabled)
    }

    func add(listener: AnyEntityListener) -> AnyCancellable {
        let box = RefBox({ [weak listener] in listener })
        listeners.append(box)
        return AnyCancellable({ [weak self] in
            if let index = self?.listeners.firstIndex(where: { $0 === box }) {
                self?.listeners.remove(at: index)
            }
        })
    }

    private func fetchPersistentHistory() {
        do {
            try fetchPersistentHistoryTransactionsAndChanges()
        } catch {
            log(log: "\(error)", type: .error)
        }
    }

    private func fetchPersistentHistoryTransactionsAndChanges() throws {
        let taskContext = newTaskContext()
        taskContext.name = "persistentHistoryContext"

        try taskContext.performAndWait {
            let historyFetchRequest = NSPersistentHistoryTransaction.fetchRequest!
            historyFetchRequest.predicate = NSPredicate(format: "author != %@", self.appTransactionAuthorName)
            let changeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: self.lastHistoryToken)
            changeRequest.fetchRequest = historyFetchRequest
            let historyResult = try taskContext.execute(changeRequest) as? NSPersistentHistoryResult
            if let transactions = historyResult?.result as? [NSPersistentHistoryTransaction], !transactions.isEmpty {
                log(log: "Received \(transactions.count) persistent history transactions.")
                var ids = [NSManagedObjectID]()
                for transaction in transactions {
                    for change in transaction.changes ?? [] where change.changeType == .insert {
                        ids.append(change.changedObjectID)
                    }
                }
                try self.deduplicate(ids: ids)
                self.lastHistoryToken = transactions.last?.token
            }
        }
    }
    
    private func deduplicate(ids: [NSManagedObjectID]) throws {
        let taskContext = newTaskContext()
        try taskContext.performAndWait {
            for id in ids {
                let duplicatable = taskContext.object(with: id) as? any Duplicatable
                try duplicatable?.deduplicate()
            }
            if taskContext.hasChanges {
                try annotateError(taskContext.save()) 
            }
        }
    }

    private func newTaskContext() -> NSManagedObjectContext {
        let taskContext = persistentContainer.newBackgroundContext()
        taskContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        taskContext.undoManager = nil
        taskContext.transactionAuthor = appTransactionAuthorName
        return taskContext
    }
    
    private func loadLastHistoryToken() -> NSPersistentHistoryToken? {
        guard let data = defaults.data(forKey: lastHistoryTokenKey) else { return nil }
        do {
            return try NSKeyedUnarchiver.unarchivedObject(ofClass: NSPersistentHistoryToken.self, from: data)
        } catch {
            assertionFailure("\(error)")
            return nil
        }
    }

    private func saveLastHistoryToken() {
        guard let token = lastHistoryToken,
              let data = try? NSKeyedArchiver.archivedData(withRootObject: token, requiringSecureCoding: true) else {
            return
        }
        defaults.set(data, forKey: lastHistoryTokenKey)
    }

    private func makePersistentContainer() -> NSPersistentContainer {
        pasteDefaultDBIfNeeded()
        let container: NSPersistentContainer
        if isCloudKitSyncDisabled {
            container = NSPersistentContainer(name: Constants.dbName)
        } else {
            container = NSPersistentCloudKitContainer(name: Constants.dbName)
        }
        container.persistentStoreDescriptions = [makePersistentStoreDescription(online: !isCloudKitSyncDisabled)]
        container.loadPersistentStores(completionHandler: { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return container
    }
    
    private func pasteDefaultDBIfNeeded() {
        let storeURL = makeStoreURL()
        guard !fileManager.fileExists(atPath: storeURL.path) else { return }
        do {
            try pasteDefaultDB(to: storeURL)
            try updateCreatedFields()
        } catch {
            log(log: "\(error)")
        }
    }
    
    private func pasteDefaultDB(to destination: URL) throws {
        guard let source = Bundle.main.url(forResource: "DefaultDataSet", withExtension: "sqlite") else { return }
        try fileManager.createDirectory(at: makeDBDirectoryURL(), withIntermediateDirectories: true)
        try fileManager.copyItem(at: source, to: destination)
    }
    
    private func updateCreatedFields() throws {
        let container = NSPersistentContainer(name: Constants.dbName)
        container.persistentStoreDescriptions = [makePersistentStoreDescription(online: false)]
        container.loadPersistentStores(completionHandler: { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        let context = container.newBackgroundContext()
        try context.performAndWait {
            let duplicatableEntities = try fetchDuplicatableEntities(persistentContainer.managedObjectModel.entities, context: context, predicate: nil)
            let now = Date.now
            for entity in duplicatableEntities {
                entity.updateCreatedField(now)
            }
            if context.hasChanges {
                try context.save()
                log(log: "Created fields have updated")
            }
        }
    }
    
    private func fetchDuplicatableEntities(_ entities: [NSEntityDescription], context: NSManagedObjectContext, predicate: NSPredicate?) throws -> [any Duplicatable] {
        let allDuplicatable = entities
            .filter({ entity in
                entity.managedObjectClassName.flatMap(NSClassFromString).map({ $0 is any Duplicatable.Type }) ?? false
            })
        return try allDuplicatable
            .flatMap({ entity in
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: try entity.name.unwrap())
                request.predicate = predicate
                return try context.fetch(request)
            })
            .compactMap({ $0 as? any Duplicatable })
    }

    private func makeDBDirectoryURL() -> URL {
        fileManager
            .containerURL(forSecurityApplicationGroupIdentifier: Constants.appGroupIdentifier)!
            .appendingPathComponent("Library")
            .appendingPathComponent("Application Support")
            .appendingPathComponent(isCloudKitSyncDisabled ? "offline" : "online")
    }
    
    private func makePersistentStoreDescription(online: Bool) -> NSPersistentStoreDescription {
        let storeURL = makeStoreURL()
        let description = NSPersistentStoreDescription(url: storeURL)
        if online {
            description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: Constants.cloudKitContainerIdentifier)
            description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        }
        return description
    }
    
    private func makeStoreURL() -> URL {
        makeDBDirectoryURL().appendingPathComponent("\(Constants.dbName).sqlite")
    }
    
    func removeCurrentDB() throws {
        try fileManager.removeItem(at: makeDBDirectoryURL())
    }
}
