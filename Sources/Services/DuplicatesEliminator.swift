import CoreData
import Combine

// Идея реализации дедупликации взята отсюда https://developer.apple.com/documentation/coredata/sharing_core_data_objects_between_icloud_users#4336852
// так же детально описал источники в Obsidian
actor DuplicatesEliminator {
    private let defaults = UserDefaults.appGroup
    private let timestampKey = "DuplicatesEliminator.lastHistoryToken"
    private let timestampManager: TimestampManager
    private let persistentContainer: NSPersistentContainer
    private let currentAuthor: TransactionAuthor
    private var cancellables: Set<AnyCancellable> = []

    init(currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer, timestampManager: TimestampManager) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
        self.timestampManager = timestampManager
        timestampManager.registerKey(timestampKey)
        Task {
            await subscribe()
        }
    }

    private func subscribe() {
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
            let backgroundContext = makeNewBackgroundContext()
            try await backgroundContext.journal.perform { () throws(JournalError) in
                try self.fetchPersistentHistoryTransactionsAndChanges(backgroundContext: backgroundContext)
            }
        } catch {
            log(error)
        }
    }

    private nonisolated func fetchPersistentHistoryTransactionsAndChanges(backgroundContext: NSManagedObjectContext) throws(JournalError) {
        let historyFetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        let predicates = TransactionAuthor.allCases.map {
            NSPredicate(format: "%K != %@", #keyPath(NSPersistentHistoryTransaction.author), $0.rawValue)
        }
        historyFetchRequest.predicate = NSCompoundPredicate(type: .and, subpredicates: predicates)
        let lastHistoryTimestamp = timestampManager.lastTimestamp(for: timestampKey)
        let changeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: lastHistoryTimestamp ?? Date.distantPast)
        changeRequest.fetchRequest = historyFetchRequest
        let historyResult = try JournalError.wrap(backgroundContext.execute(changeRequest)) as? NSPersistentHistoryResult
        if let transactions = historyResult?.result as? [NSPersistentHistoryTransaction], !transactions.isEmpty {
            log(log: "Received \(transactions.count) persistent history transactions.")
            var ids = [NSManagedObjectID]()
            for transaction in transactions {
                for change in transaction.changes ?? [] where change.changeType == .insert {
                    ids.append(change.changedObjectID)
                }
            }
            try self.deduplicate(ids: ids)
            timestampManager.updateLastTimestamp(for: timestampKey, to: transactions.last?.timestamp)
        }
    }

    private nonisolated func deduplicate(ids: [NSManagedObjectID]) throws(JournalError) {
        let backgroundContext = makeNewBackgroundContext()
        try backgroundContext.journal.performAndWait { () throws(JournalError) in
            for id in ids {
                let duplicatable = try JournalError.wrap(backgroundContext.existingObject(with: id)) as? any Duplicatable
                try duplicatable?.deduplicate(backgroundContext)
            }
            try backgroundContext.journal.save()
        }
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
            let backgroundContext = makeNewBackgroundContext()
            await backgroundContext.perform(schedule: .enqueued) {
                do throws(JournalError) {
                    try self.removeDeduplicatedRecords(before: beforeDate, context: backgroundContext)
                } catch {
                    log(error)
                }
            }
            defaults.set(Date.now, forKey: Constants.lastRemoveDeduplicatedRecordsDateKey)
        }
    }

    private nonisolated func removeDeduplicatedRecords(before date: Date, context: NSManagedObjectContext) throws(JournalError) {
        let predicate = NSPredicate(format: "\(Constants.DuplicatableFieldNames.deduplicated) != nil AND \(Constants.DuplicatableFieldNames.deduplicated) < %@", date as CVarArg)
        let duplicatableEntities = try persistentContainer.managedObjectModel.fetchDuplicatableEntities(context: context, predicate: predicate)
        for entity in duplicatableEntities {
            entity.delete(in: context)
        }
        try context.journal.save()
        if duplicatableEntities.count > 0 {
            log(log: "Removed duplicates: \(duplicatableEntities.count)")
        }
    }

    private nonisolated func makeNewBackgroundContext() -> NSManagedObjectContext {
        let backgroundContext = persistentContainer.newBackgroundContext(with: currentAuthor)
        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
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
