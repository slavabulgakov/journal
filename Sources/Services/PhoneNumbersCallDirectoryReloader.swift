import Foundation
import CallKit
import CoreData

@MainActor
final class PhoneNumbersCallDirectoryReloader {
    private let contextProvider: ContextProvider
    private let timestampManager: TimestampManager
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?
    private var debouncerTask: Task<Void, Never>?
    private static let reloadDebounceDelay: Duration = .milliseconds(500)
    private static let extensionIdentifier = "com.slavabulgakov.fild.CallDirectoryExtension"
    private static let timestampKey = "PhoneNumbersCallDirectoryReloader.lastHistoryTransactionTimestamp"

    init(contextProvider: ContextProvider, timestampManager: TimestampManager) {
        self.contextProvider = contextProvider
        self.timestampManager = timestampManager
        timestampManager.registerKey(Self.timestampKey)
        schedulePersistentHistoryProcessing()
        persistentStoreRemoteChangeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                guard let self else { continue }
                self.schedulePersistentHistoryProcessing()
            }
        }
    }

    deinit {
        persistentStoreRemoteChangeTask?.cancel()
        debouncerTask?.cancel()
    }

    private func schedulePersistentHistoryProcessing() {
        debounce(task: &debouncerTask, delay: Self.reloadDebounceDelay) { [weak self] in
            guard let self else { return }
            await self.processPersistentHistory()
        }
    }

    private func processPersistentHistory() async {
        do throws(JournalError) {
            let lastTimestamp = timestampManager.lastTimestamp(for: Self.timestampKey) ?? Date.distantPast
            let backgroundContext = makeNewBackgroundContext()
            let result = try await backgroundContext.journal.perform {
                let transactions = try self.fetchTransactions(from: backgroundContext, after: lastTimestamp)
                let shouldReload = self.shouldReload(for: transactions)
                return (transactions.last?.timestamp, shouldReload)
            }
            if let lastTransactionTimestamp = result.0 {
                timestampManager.updateLastTimestamp(for: Self.timestampKey, to: lastTransactionTimestamp)
            }
            if result.1 {
                await reloadExtension()
            }
        } catch {
            log(error)
        }
    }

    private nonisolated func fetchTransactions(from backgroundContext: NSManagedObjectContext, after date: Date) throws(JournalError) -> [NSPersistentHistoryTransaction] {
        let historyChangeRequest = try makeFetchHistoryChangeRequest(after: date)
        let historyResult = try JournalError.wrap(backgroundContext.execute(historyChangeRequest)) as? NSPersistentHistoryResult
        return historyResult?.result as? [NSPersistentHistoryTransaction] ?? []
    }

    private nonisolated func makeFetchHistoryChangeRequest(after date: Date) throws(JournalError) -> NSPersistentHistoryChangeRequest {
        let historyChangeRequest = NSPersistentHistoryChangeRequest.fetchHistory(after: date)
        guard let fetchRequest = NSPersistentHistoryTransaction.fetchRequest else {
            throw JournalError.unexpected(reason: "Failed to create NSPersistentHistoryTransaction fetch request")
        }
        historyChangeRequest.fetchRequest = fetchRequest
        return historyChangeRequest
    }

    private func reloadExtension() async {
        do {
            try await CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: Self.extensionIdentifier)
        } catch {
            if !(error is CancellationError) {
                log(JournalError.unexpected(originalError: error))
            }
        }
    }

    private nonisolated func shouldReload(for transactions: [NSPersistentHistoryTransaction]) -> Bool {
        transactions.contains(where: shouldReload)
    }

    private nonisolated func shouldReload(_ transaction: NSPersistentHistoryTransaction) -> Bool {
        (transaction.changes ?? []).contains(where: shouldReload)
    }

    private nonisolated func shouldReload(_ change: NSPersistentHistoryChange) -> Bool {
        guard change.changedObjectID.entity.name == PhoneNumber.entity().name else { return false }
        switch change.changeType {
        case .insert:
            return true
        case .update:
            let updatedPropertyNames = (change.updatedProperties ?? []).lazy.map(\.name)
            return updatedPropertyNames.contains(#keyPath(PhoneNumber.title))
                || updatedPropertyNames.contains(#keyPath(PhoneNumber.isRemoved))
        default:
            return false
        }
    }

    private func makeNewBackgroundContext() -> NSManagedObjectContext {
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        backgroundContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        backgroundContext.undoManager = nil
        return backgroundContext
    }
}
