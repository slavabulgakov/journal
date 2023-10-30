import CoreData
import Combine
import CloudKit

final class CoreData {
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }
    private let lastHistoryTokenKey = "last_history_token"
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
        NotificationCenter.default.addObserver(forName: .NSPersistentStoreRemoteChange, object: nil, queue: nil) { _ in
            Task {
                await self.fetchPersistentHistory()
            }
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

    private func fetchPersistentHistory() async {
        do {
            try await fetchPersistentHistoryTransactionsAndChanges()
        } catch {
            log(log: "\(error)", type: .error)
        }
    }

    private func fetchPersistentHistoryTransactionsAndChanges() async throws {
        let taskContext = newTaskContext()
        taskContext.name = "persistentHistoryContext"

        try await taskContext.perform {
            let changeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: self.lastHistoryToken)
            let historyResult = try taskContext.execute(changeRequest) as? NSPersistentHistoryResult
            if let history = historyResult?.result as? [NSPersistentHistoryTransaction], !history.isEmpty {
                self.mergePersistentHistoryChanges(from: history)
            }
        }
    }

    private func mergePersistentHistoryChanges(from history: [NSPersistentHistoryTransaction]) {
        log(log: "Received \(history.count) persistent history transactions.")
        viewContext.perform {
            for transaction in history {
                self.viewContext.mergeChanges(fromContextDidSave: transaction.objectIDNotification())
            }
        }
        lastHistoryToken = history.last?.token
    }

    private func newTaskContext() -> NSManagedObjectContext {
        let taskContext = persistentContainer.newBackgroundContext()
        taskContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        taskContext.undoManager = nil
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
