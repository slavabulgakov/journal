import CoreData

// Идею взял отсюда: https://fatbobman.com/en/posts/persistenthistorytracking/ и отсюда https://github.com/fatbobman/PersistentHistoryTrackingKit
actor DataSyncer {
    private let currentAuthor: TransactionAuthor
    private let persistentContainer: NSPersistentContainer
    private let timestampManager: TimestampManager
    private let baseTimestampKey = "DataSyncer.lastHistoryToken"
    private var currentTimestampKey: String { makeTimestampKey(currentAuthor) }
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?

    init(_ currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer, timestampManager: TimestampManager) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
        self.timestampManager = timestampManager
        Task {
            await start()
        }
    }

    deinit {
        persistentStoreRemoteChangeTask?.cancel()
        persistentStoreRemoteChangeTask = nil
    }

    private func start() {
        for author in TransactionAuthor.allCases {
            timestampManager.registerKey(makeTimestampKey(author))
        }
        persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                await self?.process()
            }
        }
    }

    private func process() async {
        do throws(JournalError) {
            let transactions = try await fetch()
            sync(transactions)
        } catch {
            log(error)
        }
    }

    private func fetch() async throws(JournalError) -> [NSPersistentHistoryTransaction] {
        let lastTimestamp = timestampManager.lastTimestamp(for: currentTimestampKey) ?? Date.distantPast
        let backgroundContext = makeNewBackgroundContext()
        let transactions = try await backgroundContext.journal.perform { () throws(JournalError) in
            let historyChangeRequest = try self.makeFetchHistoryChangeRequest(from: lastTimestamp)
            let historyResult = try JournalError.wrap(backgroundContext.execute(historyChangeRequest)) as? NSPersistentHistoryResult
            return historyResult?.result as? [NSPersistentHistoryTransaction] ?? []
        }
        let changesCount = transactions.map { $0.changes?.count ?? 0 }.reduce(0, +)
        if changesCount > 0 {
            log(log: "Fetched transactions: \(transactions.count), changes: \(changesCount), author: \(currentAuthor), last history transaction timestamp: \(DateFormatter.ddMMyyHHmmssSSSS.string(from: lastTimestamp))")
        }
        return transactions
    }

    private nonisolated func makeFetchHistoryChangeRequest(from date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyChangeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: date)
        let fetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        fetchRequest.predicate = makePredicateForAllAuthors(except: currentAuthor)
        historyChangeRequest.fetchRequest = fetchRequest
        return historyChangeRequest
    }

    private nonisolated func makePredicateForAllAuthors(except currentAuthor: TransactionAuthor) -> NSPredicate {
        let predicates = TransactionAuthor.allCases.filter { $0 != currentAuthor }
            .map { author in
                NSPredicate(format: "%K = %@", #keyPath(NSPersistentHistoryTransaction.author), author.rawValue)
            }
        return NSCompoundPredicate(type: .or, subpredicates: predicates)
    }

    private func sync(_ transactions: [NSPersistentHistoryTransaction]) {
        guard let lastTimestamp = transactions.last?.timestamp else { return }
        merge(transactions, into: persistentContainer.viewContext)
        timestampManager.updateLastTimestamp(for: currentTimestampKey, to: lastTimestamp)
        if !transactions.isEmpty {
            log(log: "Merged transactions: \(transactions.count), updated last history transaction timestamp to: \(DateFormatter.ddMMyyHHmmssSSSS.string(from: lastTimestamp)), for author: \(currentAuthor)")
        }
    }

    private func merge(_ transactions: [NSPersistentHistoryTransaction], into context: NSManagedObjectContext) {
        for transaction in transactions {
            guard let userInfo = transaction.objectIDNotification().userInfo else { continue }
            NSManagedObjectContext.mergeChanges(fromRemoteContextSave: userInfo, into: [context])
        }
    }

    private func makeTimestampKey(_ author: TransactionAuthor) -> String {
        baseTimestampKey + ".\(author.rawValue)"
    }

    private nonisolated func makeNewBackgroundContext() -> NSManagedObjectContext {
        let backgroundContext = persistentContainer.newBackgroundContext(with: currentAuthor)
        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
    }
}
