import Foundation
import CoreData

// Идею взял отсюда: https://fatbobman.com/en/posts/persistenthistorytracking/ и отсюда https://github.com/fatbobman/PersistentHistoryTrackingKit
final class DataSyncer {
    private let currentAuthor: TransactionAuthor
    private let defaults = UserDefaults.appGroup
    private let lastHistoryTokenKey = "DataSyncer.lastHistoryToken"
    private let persistentContainer: NSPersistentContainer
    private lazy var backgroundContext: NSManagedObjectContext = {
        let context = persistentContainer.newBackgroundContext(with: currentAuthor)
        context.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        context.undoManager = nil
        return context
    }()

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
        let lastTimestamp = lastHistoryTransactionTimestamp(for: currentAuthor) ?? Date.distantPast
        let transactions = try await backgroundContext.journal.perform { () throws(JournalError) in
            let historyChangeRequest = try self.makeFetchHistoryChangeRequest(from: lastTimestamp)
            let historyResult = try JournalError.wrap(self.backgroundContext.execute(historyChangeRequest)) as? NSPersistentHistoryResult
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
        updateLastHistoryTransactionTimestamp(for: currentAuthor, to: lastTimestamp)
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
        guard let timestamp = lastCommonTransactionTimestamp(in: TransactionAuthor.allCases) else { return }
        try await backgroundContext.journal.perform { () throws(JournalError) in
            let request = try self.makeDeleteHistoryChangeRequest(before: timestamp)
            _ = try JournalError.wrap(self.backgroundContext.execute(request))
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

    private func lastCommonTransactionTimestamp(in authors: [TransactionAuthor]) -> Date? {
        let sevenDaysAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        let timestamp = authors.compactMap { lastHistoryTransactionTimestamp(for: $0) }.min() ?? sevenDaysAgo
        return max(timestamp, sevenDaysAgo)
    }

    private func lastHistoryTransactionTimestamp(for author: TransactionAuthor) -> Date? {
        let key = key(for: author)
        return defaults.object(forKey: key) as? Date
    }

    private func updateLastHistoryTransactionTimestamp(for author: TransactionAuthor, to newDate: Date?) {
        let key = key(for: author)
        defaults.set(newDate, forKey: key)
    }

    private func key(for author: TransactionAuthor) -> String {
        lastHistoryTokenKey + "." + author.rawValue
    }
}
