import CoreData

@MainActor
final class EntityCountMonitor<Entity: NSManagedObject>: ObservableObject {
    private let makeFetchRequest: @Sendable (NSManagedObjectContext) -> NSFetchRequest<Entity>
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?
    private var lastTimestamp = Date.now
    private let persistentContainer: NSPersistentContainer
    private var debouncerTask: Task<Void, Never>?
    private let entityName = Entity.self.entity().name!
    @Published var count: Int?

    init(makeFetchRequest: @escaping @Sendable (NSManagedObjectContext) -> NSFetchRequest<Entity>, persistentContainer: NSPersistentContainer) {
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
        debouncerTask?.cancel()
        debouncerTask = nil
    }

    private func start() {
        persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                guard let self else { continue }
                self.debounce(delay: .milliseconds(500)) {
                    await self.updateCount(forced: false)
                }
            }
        }
    }

    private func debounce(delay: Duration, action: @escaping () async -> Void) {
        debouncerTask?.cancel()
        debouncerTask = Task {
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            await action()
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
        let makeFetchRequest = makeFetchRequest
        return try await backgroundContext.journal.perform { () throws(JournalError) in
            let fetchRequest = makeFetchRequest(backgroundContext)
            if forceFetch {
                return try self.fetchCount(from: backgroundContext, for: fetchRequest)
            } else if try self.shouldFetchCount(backgroundContext: backgroundContext, after: lastTimestamp) {
                return try self.fetchCount(from: backgroundContext, for: fetchRequest)
            }
            return nil
        }
    }

    private nonisolated func fetchCount(from backgroundContext: NSManagedObjectContext, for fetchRequest: NSFetchRequest<Entity>) throws(JournalError) -> Int {
        try JournalError.wrap(backgroundContext.count(for: fetchRequest))
    }

    private nonisolated func shouldFetchCount(backgroundContext: NSManagedObjectContext, after date: Date) throws(JournalError) -> Bool {
        let transactions = try fetchTransactions(from: backgroundContext, after: date)
        for transaction in transactions {
            let changes = transaction.changes ?? []
            for change in changes {
                if (change.changeType == .insert || change.changeType == .delete) && change.changedObjectID.entity.name == entityName {
                    return true
                }
            }
        }
        return false
    }

    private nonisolated func fetchTransactions(from backgroundContext: NSManagedObjectContext, after date: Date) throws(JournalError) -> [NSPersistentHistoryTransaction] {
        let historyChangeRequest = try makeFetchHistoryChangeRequest(after: date)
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
