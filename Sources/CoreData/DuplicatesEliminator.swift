import CoreData
import Combine

// Идея реализации дедупликации взята отсюда https://developer.apple.com/documentation/coredata/sharing_core_data_objects_between_icloud_users#4336852
// так же детально описал источники в Obsidian
final class DuplicatesEliminator {
    private let defaults = UserDefaults.appGroup
    private let persistentContainer: NSPersistentContainer
    private let lastHistoryTokenKey = "DuplicatesEliminator.lastHistoryToken"
    private let contextProvider: ContextProvider
    private lazy var lastHistoryToken: NSPersistentHistoryToken? = loadLastHistoryToken() {
        didSet {
            saveLastHistoryToken()
        }
    }
    private lazy var context: NSManagedObjectContext = {
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
    }()
    private var cancellables: Set<AnyCancellable> = []

    @MainActor
    init(persistentContainer: NSPersistentContainer, contextProvider: ContextProvider) {
        self.persistentContainer = persistentContainer
        self.contextProvider = contextProvider

        let persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                await self?.fetchPersistentHistory()
            }
        }
        cancellables.insert(AnyCancellable(persistentStoreRemoteChangeTask.cancel))

        let eventChangedNotificationTask = Task { [weak self, persistentContainer] in
            let notifications = NotificationCenter
                .default
                .notifications(named: NSPersistentCloudKitContainer.eventChangedNotification, object: persistentContainer)
                .compactMap({ PersistentCloudKitContainerEvent($0) })
            for await event in notifications {
                await self?.removeOldDeduplicatedRecords(event)
            }
        }
        cancellables.insert(AnyCancellable(eventChangedNotificationTask.cancel))
    }

    private func fetchPersistentHistory() async {
        do throws(JournalError) {
            try await fetchPersistentHistoryTransactionsAndChanges()
        } catch {
            log(error)
        }
    }

    private func fetchPersistentHistoryTransactionsAndChanges() async throws(JournalError) {
        try await context.journal.perform { () throws(JournalError) in
            let historyFetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
            let predicates = TransactionAuthor.allCases.map { NSPredicate(format: "author != %@", $0.rawValue) }
            historyFetchRequest.predicate = NSCompoundPredicate(type: .and, subpredicates: predicates)
            let changeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: self.lastHistoryToken)
            changeRequest.fetchRequest = historyFetchRequest
            let historyResult = try JournalError.wrap(self.context.execute(changeRequest)) as? NSPersistentHistoryResult
            if let transactions = historyResult?.result as? [NSPersistentHistoryTransaction], !transactions.isEmpty {
                log(log: "Received \(transactions.count) persistent history transactions.")
                var ids = [NSManagedObjectID]()
                for transaction in transactions {
                    for change in transaction.changes ?? [] where change.changeType == .insert {
                        ids.append(change.changedObjectID)
                    }
                }
                try self.deduplicate(ids: ids, context: self.context)
                self.lastHistoryToken = transactions.last?.token
            }
        }
    }

    private func deduplicate(ids: [NSManagedObjectID], context: NSManagedObjectContext) throws(JournalError) {
        for id in ids {
            let duplicatable = context.object(with: id) as? any Duplicatable
            try duplicatable?.deduplicate(context)
        }
        try context.journal.saveIfNeeded()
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

    private func removeOldDeduplicatedRecords(_ event: PersistentCloudKitContainerEvent) async {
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
            await context.perform(schedule: .enqueued) {
                do throws(JournalError) {
                    try self.removeDeduplicatedRecords(before: beforeDate, context: self.context)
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
        if duplicatableEntities.count > 0 {
            log(log: "Removed duplicates: \(duplicatableEntities.count)")
        }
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
}
