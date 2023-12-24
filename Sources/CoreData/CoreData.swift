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
    }
    
    var isCloudKitSyncDisabled: Bool {
        Constants.isCloudKitSyncDisabledByProcessArgument || 
        UserDefaults.appGroup.bool(forKey: Constants.isCloudKitSyncDisabled)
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
        let context = container.viewContext
        let now = Date()
        try container
            .managedObjectModel
            .entities
            .compactMap({ entity in
                if let className = entity.managedObjectClassName, let `class` = NSClassFromString(className), `class` is any Duplicatable.Type {
                    return entity
                } else {
                    return nil
                }
            })
            .flatMap({ (entity: NSEntityDescription) in
                try context.fetch(NSFetchRequest<NSFetchRequestResult>(entityName: entity.name!))
            })
            .compactMap({ $0 as? any Duplicatable })
            .forEach({
                $0.updateCreatedField(now)
            })
        
        if context.hasChanges {
            try context.save()
            log(log: "Created fields have updated")
        }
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
