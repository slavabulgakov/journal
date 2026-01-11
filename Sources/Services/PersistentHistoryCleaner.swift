import CoreData

actor PersistentHistoryCleaner {
    private let timestampManager: TimestampManager
    private let persistentContainer: NSPersistentContainer
    private let currentAuthor: TransactionAuthor
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?

    init(_ currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer, timestampManager: TimestampManager) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
        self.timestampManager = timestampManager
        Task { await start() }
    }

    deinit {
        persistentStoreRemoteChangeTask?.cancel()
        persistentStoreRemoteChangeTask = nil
    }

    private func start() {
        persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                do throws(JournalError) {
                    try await self?.clean()
                } catch {
                    log(error)
                }
            }
        }
    }

    private func clean() async throws(JournalError) {
        guard let timestamp = timestampManager.oldestTimestamp() else { return }
        let backgroundContext = makeNewBackgroundContext()
        try await backgroundContext.journal.perform { () throws(JournalError) in
            let request = try self.makeDeleteHistoryChangeRequest(before: timestamp)
            _ = try JournalError.wrap(backgroundContext.execute(request))
        }
    }

    private nonisolated func makeDeleteHistoryChangeRequest(before date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyStoreRequest = NSPersistentHistoryChangeRequest.deleteHistory(before: date)
        let fetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        fetchRequest.predicate = makePredicateForAllAuthors()
        historyStoreRequest.fetchRequest = fetchRequest
        return historyStoreRequest
    }

    private nonisolated func makePredicateForAllAuthors() -> NSPredicate {
        let predicates = TransactionAuthor.allCases.map({ author in
            NSPredicate(format: "%K = %@", #keyPath(NSPersistentHistoryTransaction.author), author.rawValue)
        })
        return NSCompoundPredicate(type: .or, subpredicates: predicates)
    }

    private nonisolated func makeNewBackgroundContext() -> NSManagedObjectContext {
        let backgroundContext = persistentContainer.newBackgroundContext(with: currentAuthor)
        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
    }
}
