import CallKit
import CoreData

actor CloudKitPhoneNumbersCallDirectoryReloader {
    private let contextProvider: ContextProvider
    private let timestampManager: TimestampManager
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?
    private var debouncerTask: Task<Void, Never>?

    init(contextProvider: ContextProvider, timestampManager: TimestampManager) {
        self.contextProvider = contextProvider
        self.timestampManager = timestampManager
        Task(priority: .background) {
            await subscribeOnCloudKitNotifications()
        }
    }

    deinit {
        persistentStoreRemoteChangeTask?.cancel()
        debouncerTask?.cancel()
    }

    private func subscribeOnCloudKitNotifications() {
        persistentStoreRemoteChangeTask = Task(priority: .background) { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange) {
                guard let self else { continue }
                await self.schedulePersistentHistoryProcessing()
            }
        }
    }

    private func schedulePersistentHistoryProcessing() {
        debouncerTask = debounce(task: debouncerTask, delay: .seconds(1)) { [weak self] in
            guard let self else { return }
            guard await CXCallDirectoryManager.sharedInstance.journal.isExtensionEnabled() else { return }
            await processPersistentHistory()
        }
    }

    private func processPersistentHistory() async {
        let timestampKey = Constants.lastHandledPhoneNumberTimestampKey
        timestampManager.registerKey(timestampKey)
        let lastTimestamp = timestampManager.lastTimestamp(for: timestampKey) ?? .distantPast
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        do throws(JournalError) {
            try await backgroundContext.journal.perform { () throws(JournalError) in
                let request = PhoneNumber.makeBaseFetchRequest([
                    .init(format: "%K > %@", #keyPath(PhoneNumber.edited), lastTimestamp as CVarArg),
                ])
                let count = try JournalError.wrap(backgroundContext.count(for: request))
                if count > 0 {
                    CXCallDirectoryManager.sharedInstance.journal.reloadExtension()
                }
            }
        } catch {
            log(error)
        }
    }
}
