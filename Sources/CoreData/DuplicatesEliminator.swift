import CoreData
import Combine

// Идея реализации дедупликации взята отсюда  https://developer.apple.com/documentation/coredata/sharing_core_data_objects_between_icloud_users#4336852
// так же детально описал источники в Obsidian
final class DuplicatesEliminator {
    private let defaults = UserDefaults.appGroup
    private let persistentContainer: NSPersistentContainer
    private let lastHistoryTokenKey = "DuplicatesEliminator.lastHistoryToken"
    private let actor: CoreData.AppActor
    private lazy var lastHistoryToken: NSPersistentHistoryToken? = loadLastHistoryToken() {
        didSet {
            saveLastHistoryToken()
        }
    }
    private var cancellables: Set<AnyCancellable> = []

    @MainActor
    static func start(_ persistentContainer: NSPersistentContainer, actor: CoreData.AppActor) -> DuplicatesEliminator {
        Self.init(persistentContainer, actor: actor)
    }

    struct PersistentCloudKitContainerEvent {
        let endDate: Date?
        let type: NSPersistentCloudKitContainer.EventType
        let succeeded: Bool

        init?(_ notification: NotificationCenter.Notifications.Element) {
            guard let value = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey],
                    let event = value as? NSPersistentCloudKitContainer.Event else { return nil }
            endDate = event.endDate
            type = event.type
            succeeded = event.succeeded
        }
    }

    @MainActor
    private init(_ persistentContainer: NSPersistentContainer, actor: CoreData.AppActor) {
        self.persistentContainer = persistentContainer
        self.actor = actor

        let persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                self?.fetchPersistentHistory()
            }
        }
        cancellables.insert(AnyCancellable(persistentStoreRemoteChangeTask.cancel))

        let eventChangedNotificationTask = Task { [weak self] in
            let notifications = NotificationCenter
                .default
                .notifications(named: NSPersistentCloudKitContainer.eventChangedNotification, object: persistentContainer)
                .compactMap({ PersistentCloudKitContainerEvent($0) })
            for await event in notifications {
                self?.removeOldDeduplicatedRecords(event)
            }
        }
        cancellables.insert(AnyCancellable(eventChangedNotificationTask.cancel))
    }
    
    private func fetchPersistentHistory() {
        do throws(JournalError) {
            try fetchPersistentHistoryTransactionsAndChanges()
        } catch {
            log(error)
        }
    }

    private func fetchPersistentHistoryTransactionsAndChanges() throws(JournalError) {
        let taskContext = newTaskContext()
        taskContext.name = "persistentHistoryContext"

        try taskContext.journal.performAndWait { () throws(JournalError) in
            let historyFetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
            historyFetchRequest.predicate = NSPredicate(format: "author != %@", self.actor.rawValue)
            let changeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: self.lastHistoryToken)
            changeRequest.fetchRequest = historyFetchRequest
            let historyResult = try JournalError.wrap(taskContext.execute(changeRequest)) as? NSPersistentHistoryResult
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
    
    private func deduplicate(ids: [NSManagedObjectID]) throws(JournalError) {
        let taskContext = newTaskContext()
        try taskContext.journal.performAndWait { () throws(JournalError) in
            for id in ids {
                let duplicatable = taskContext.object(with: id) as? any Duplicatable
                try duplicatable?.deduplicate(taskContext)
            }
            try taskContext.journal.saveIfNeeded()
        }
    }
    
    private func newTaskContext() -> NSManagedObjectContext {
        let taskContext = persistentContainer.newBackgroundContext()
        taskContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        taskContext.undoManager = nil
        taskContext.transactionAuthor = actor.rawValue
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
    
    private func removeOldDeduplicatedRecords(_ event: PersistentCloudKitContainerEvent) {
        guard event.succeeded else {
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
        if let date = defaults.value(forKey: Constants.lastRemoveDeduplicatedRecordsDateKey) as? Date,
           Date.now.timeIntervalSince(date) < Constants.removeDeduplicatedRecordsInterval {
            return
        }
        if let lastExportDate = defaults.value(forKey: Constants.cloudKitLastExportDateKey) as? Date,
           let lastImportDate = defaults.value(forKey: Constants.cloudKitLastImportDateKey) as? Date {
            let earlierDate = min(lastExportDate, lastImportDate)
            let beforeDate = Date(timeInterval: -Constants.removeDeduplicatedRecordsInterval, since: earlierDate)
            let taskContext = newTaskContext()
            taskContext.perform {
                do throws(JournalError) {
                    try self.removeDeduplicatedRecords(before: beforeDate, context: taskContext)
                } catch {
                    log(error)
                }
            }
            defaults.set(Date.now, forKey: Constants.lastRemoveDeduplicatedRecordsDateKey)
        }
    }
    
    private func removeDeduplicatedRecords(before date: Date, context: NSManagedObjectContext) throws(JournalError) {
        let predicate = NSPredicate(format: "\(Constants.deduplicatedFieldName) != nil AND \(Constants.deduplicatedFieldName) < %@", date as CVarArg)
        let duplicatableEntities = try persistentContainer.managedObjectModel.fetchDuplicatableEntities(context: context, predicate: predicate)
        duplicatableEntities.forEach(context.delete)
        try context.journal.saveIfNeeded()
        log(log: "Removed \(duplicatableEntities.count) duplicates")
    }
}
