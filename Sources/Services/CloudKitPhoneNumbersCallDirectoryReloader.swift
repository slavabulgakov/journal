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
            guard await isExtensionEnabled() else { return }
            await processPersistentHistory()
        }
    }

    private func isExtensionEnabled() async -> Bool {
        do {
            let status = try await CXCallDirectoryManager.sharedInstance.enabledStatusForExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier)
            guard case .enabled = status else {
                return false
            }
            return true
        } catch {
            log(JournalError.unexpected(originalError: error))
            return false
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
                    CloudKitPhoneNumbersCallDirectoryReloader.reloadExtension()
                }
            }
        } catch {
            log(error)
        }
    }

    private static func reloadExtension() {
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier) { error in
            guard let error else { return }
            log(JournalError.unexpected(originalError: error))
        }
    }
}
