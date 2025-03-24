import CoreData
import Combine

// Идея реализации дедупликации взята отсюда https://developer.apple.com/documentation/coredata/sharing_core_data_objects_between_icloud_users#4336852
// так же детально описал источники в Obsidian
final class DuplicatesEliminator {
    private let defaults = UserDefaults.appGroup
    private let timestampManager = TimestampManager(uniqueKey: "DuplicatesEliminator.lastHistoryToken")
    private let persistentContainer: NSPersistentContainer
    private let contextProvider: ContextProvider
    private let currentAuthor: TransactionAuthor
    private lazy var lastHistoryToken: Date? = timestampManager.lastHistoryTransactionTimestamp(for: currentAuthor) {
        didSet {
            timestampManager.updateLastHistoryTransactionTimestamp(for: currentAuthor, to: lastHistoryToken)
        }
    }
    private lazy var backgroundContext: NSManagedObjectContext = {
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
    }()
    private var cancellables: Set<AnyCancellable> = []

    @MainActor
    init(currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer, contextProvider: ContextProvider) {
        self.currentAuthor = currentAuthor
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
        try await backgroundContext.journal.perform { () throws(JournalError) in
            let historyFetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
            let predicates = TransactionAuthor.allCases.map { NSPredicate(format: "author != %@", $0.rawValue) }
            historyFetchRequest.predicate = NSCompoundPredicate(type: .and, subpredicates: predicates)
            let changeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: self.lastHistoryToken ?? Date.distantPast)
            changeRequest.fetchRequest = historyFetchRequest
            let historyResult = try JournalError.wrap(self.backgroundContext.execute(changeRequest)) as? NSPersistentHistoryResult
            if let transactions = historyResult?.result as? [NSPersistentHistoryTransaction], !transactions.isEmpty {
                log(log: "Received \(transactions.count) persistent history transactions.")
                var ids = [NSManagedObjectID]()
                for transaction in transactions {
                    for change in transaction.changes ?? [] where change.changeType == .insert {
                        ids.append(change.changedObjectID)
                    }
                }
                try self.deduplicate(ids: ids, backgroundContext: self.backgroundContext)
                self.lastHistoryToken = transactions.last?.timestamp
            }
        }
    }

    private func deduplicate(ids: [NSManagedObjectID], backgroundContext: NSManagedObjectContext) throws(JournalError) {
        for id in ids {
            let duplicatable = backgroundContext.object(with: id) as? any Duplicatable
            try duplicatable?.deduplicate(backgroundContext)
        }
        try backgroundContext.journal.saveIfNeeded()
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
            await backgroundContext.perform(schedule: .enqueued) {
                do throws(JournalError) {
                    try self.removeDeduplicatedRecords(before: beforeDate, context: self.backgroundContext)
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
