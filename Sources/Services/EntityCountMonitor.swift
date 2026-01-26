import CoreData

@MainActor
final class EntityCountMonitor<Entity: NSManagedObject>: ObservableObject {
    private var makeFetchRequest: () -> NSFetchRequest<Entity>
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?
    private var lastTimestamp = Date.now
    private let persistentContainer: NSPersistentContainer
    private let debouncer = Debouncer()
    @Published var count: Int?

    init(makeFetchRequest: @escaping () -> NSFetchRequest<Entity>, persistentContainer: NSPersistentContainer) {
        self.makeFetchRequest = makeFetchRequest
        self.persistentContainer = persistentContainer
        Task {
            await updateCount(forced: true)
        }
        start()
    }

    deinit {
        persistentStoreRemoteChangeTask?.cancel()
        persistentStoreRemoteChangeTask = nil
    }

    private func start() {
        persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                self?.debouncer.schedule(delay: .milliseconds(500)) { [weak self] in
                    await self?.updateCount(forced: false)
                }
            }
        }
    }

    private func updateCount(forced: Bool) async {
        do throws(JournalError) {
            if let c = try await fetchCount(forceFetch: forced) {
                count = c
            }
        } catch {
            log(error)
        }
    }

    private func fetchCount(forceFetch: Bool) async throws(JournalError) -> Int? {
        let lastTimestamp = lastTimestamp
        self.lastTimestamp = .now
        let backgroundContext = makeNewBackgroundContext()
        return try await backgroundContext.journal.perform { () throws(JournalError) in
            if forceFetch {
                return try self.fetchCount(from: backgroundContext)
            } else if try self.shouldFetchCount(backgroundContext: backgroundContext, after: lastTimestamp) {
                return try self.fetchCount(from: backgroundContext)
            }
            return nil
        }
    }

    private nonisolated func fetchCount(from backgroundContext: NSManagedObjectContext) throws(JournalError) -> Int {
        assert2(!Thread.isMainThread, "This method must not be called from the main thread.")
        let request = DispatchQueue.main.sync {
            self.makeFetchRequest()
        }
        return try JournalError.wrap(backgroundContext.count(for: request))
    }

    private nonisolated func shouldFetchCount(backgroundContext: NSManagedObjectContext, after date: Date) throws(JournalError) -> Bool {
        let transactions = try fetchTransactions(from: backgroundContext, after: date)
        for transaction in transactions {
            let changes = transaction.changes ?? []
            for change in changes {
                if (change.changeType == .insert || change.changeType == .delete) && change.changedObjectID.entity.name == Entity.self.entity().name {
                    return true
                }
            }
        }
        return false
    }

    private nonisolated func fetchTransactions(from backgroundContext: NSManagedObjectContext, after date: Date) throws(JournalError) -> [NSPersistentHistoryTransaction] {
        let historyChangeRequest = try self.makeFetchHistoryChangeRequest(after: date)
        let historyResult = try JournalError.wrap(backgroundContext.execute(historyChangeRequest)) as? NSPersistentHistoryResult
        return historyResult?.result as? [NSPersistentHistoryTransaction] ?? []
    }

    private nonisolated func makeFetchHistoryChangeRequest(after date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyChangeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: date)
        historyChangeRequest.fetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        return historyChangeRequest
    }

    private nonisolated func makeNewBackgroundContext() -> NSManagedObjectContext {
        // i created a context without an author because i use this created context only for reading, not writing.
        // if i created it for writing, i would use an author.
        let backgroundContext = persistentContainer.newBackgroundContext()

        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
    }
}
