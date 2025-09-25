import CoreData

// Идею взял отсюда: https://fatbobman.com/en/posts/persistenthistorytracking/ и отсюда https://github.com/fatbobman/PersistentHistoryTrackingKit
final class DataSyncer: Sendable {
    private let currentAuthor: TransactionAuthor
    private let timestampManager = TimestampManager(uniqueKey: "DataSyncer.lastHistoryToken")
    private let persistentContainer: NSPersistentContainer

    init(_ currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
    }

    @MainActor
    func start() {
        Task {
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                await process()
            }
        }
    }

    private func process() async {
        do throws(JournalError) {
            let transactions = try await fetch()
            sync(transactions)
            try await clean()
        } catch {
            log(error)
        }
    }

    private func fetch() async throws(JournalError) -> [NSPersistentHistoryTransaction] {
        let lastTimestamp = timestampManager.lastTimestamp(for: currentAuthor) ?? Date.distantPast
        let backgroundContext = makeNewBackgroundContext()
        let transactions = try await backgroundContext.journal.perform { () throws(JournalError) in
            let historyChangeRequest = try self.makeFetchHistoryChangeRequest(from: lastTimestamp)
            let historyResult = try JournalError.wrap(backgroundContext.execute(historyChangeRequest)) as? NSPersistentHistoryResult
            return historyResult?.result as? [NSPersistentHistoryTransaction] ?? []
        }
        let changesCount = transactions.map { $0.changes?.count ?? 0 }.reduce(0, +)
        if changesCount > 0 {
            log(log: "Fetched transactions: \(transactions.count), changes: \(changesCount), author: \(currentAuthor), last history transaction timestamp: \(dateFormatter.string(from: lastTimestamp))")
        }
        return transactions
    }

    private func makeFetchHistoryChangeRequest(from date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyChangeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: date)
        let fetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        fetchRequest.predicate = makePredicateForAllAuthors(except: currentAuthor)
        historyChangeRequest.fetchRequest = fetchRequest
        return historyChangeRequest
    }

    private func makePredicateForAllAuthors(except currentAuthor: TransactionAuthor) -> NSPredicate {
        let predicates = TransactionAuthor.allCases.filter { $0 != currentAuthor }
            .map { author in
                NSPredicate(format: "%K = %@", #keyPath(NSPersistentHistoryTransaction.author), author.rawValue)
            }
        return NSCompoundPredicate(type: .or, subpredicates: predicates)
    }

    private func sync(_ transactions: [NSPersistentHistoryTransaction]) {
        guard let lastTimestamp = transactions.last?.timestamp else { return }
        merge(transactions, into: persistentContainer.viewContext)
        timestampManager.updateLastTimestamp(for: currentAuthor, to: lastTimestamp)
        if !transactions.isEmpty {
            log(log: "Merged transactions: \(transactions.count), updated last history transaction timestamp to: \(dateFormatter.string(from: lastTimestamp)), for author: \(currentAuthor)")
        }
    }

    private func merge(_ transactions: [NSPersistentHistoryTransaction], into context: NSManagedObjectContext) {
        for transaction in transactions {
            guard let userInfo = transaction.objectIDNotification().userInfo else { continue }
            NSManagedObjectContext.mergeChanges(fromRemoteContextSave: userInfo, into: [context])
        }
    }

    private func clean() async throws(JournalError) {
        guard let timestamp = timestampManager.oldestTimestamp(for: TransactionAuthor.allCases) else { return }
        let backgroundContext = makeNewBackgroundContext()
        try await backgroundContext.journal.perform { () throws(JournalError) in
            let request = try self.makeDeleteHistoryChangeRequest(before: timestamp)
            _ = try JournalError.wrap(backgroundContext.execute(request))
        }
    }

    private func makeDeleteHistoryChangeRequest(before date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyStoreRequest = NSPersistentHistoryChangeRequest.deleteHistory(before: date)
        let fetchRequest = try NSPersistentHistoryTransaction.fetchRequest.unwrap()
        fetchRequest.predicate = makePredicateForAllAuthors()
        historyStoreRequest.fetchRequest = fetchRequest
        return historyStoreRequest
    }

    private func makePredicateForAllAuthors() -> NSPredicate {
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
