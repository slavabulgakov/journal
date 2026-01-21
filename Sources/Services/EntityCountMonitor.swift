import CoreData

@MainActor
final class EntityCountMonitor<Entity: NSManagedObject>: ObservableObject {
    private var fetchRequest: NSFetchRequest<Entity>
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?
    private let viewContext: NSManagedObjectContext
    private var lastTimestamp = Date.now
    @Published var count: Int

    init(fetchRequest: NSFetchRequest<Entity>, viewContext: NSManagedObjectContext) {
        self.fetchRequest = fetchRequest
        self.viewContext = viewContext
        do {
            count = try Self.fetchCount(context: viewContext, request: fetchRequest)
        } catch {
            count = 0
            log(error)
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
                await self?.process()
            }
        }
    }

    private func process() async {
        defer {
            lastTimestamp = .now
        }
        do throws(JournalError) {
            let transactions = try await fetch()
            try updateCount(with: transactions)
        } catch {
            log(error)
        }
    }

    private func fetch() async throws(JournalError) -> [NSPersistentHistoryTransaction] {
        let lastTimestamp = lastTimestamp
        let viewContext = viewContext
        let transactions = try await viewContext.journal.perform { () throws(JournalError) in
            let historyChangeRequest = try self.makeFetchHistoryChangeRequest(from: lastTimestamp)
            let historyResult = try JournalError.wrap(viewContext.execute(historyChangeRequest)) as? NSPersistentHistoryResult
            return historyResult?.result as? [NSPersistentHistoryTransaction] ?? []
        }
        return transactions
    }

    private func updateCount(with transactions: [NSPersistentHistoryTransaction]) throws(JournalError) {
        for transaction in transactions {
            let changes = transaction.changes ?? []
            for change in changes {
                if (change.changeType == .insert || change.changeType == .delete) && change.changedObjectID.entity.name == Entity.self.entity().name {
                    count = try Self.fetchCount(context: viewContext, request: fetchRequest)
                    return
                }
            }
        }
    }

    private nonisolated func makeFetchHistoryChangeRequest(from date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyChangeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: date)
        historyChangeRequest.fetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        return historyChangeRequest
    }

    private static func fetchCount(context: NSManagedObjectContext, request: NSFetchRequest<Entity>) throws(JournalError) -> Int {
        try JournalError.wrap(context.count(for: request))
    }
}
