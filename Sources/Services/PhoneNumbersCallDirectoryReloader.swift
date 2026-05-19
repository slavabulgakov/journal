import Foundation
import CallKit
import CoreData

@MainActor
final class PhoneNumbersCallDirectoryReloader {
    private let viewContext: NSManagedObjectContext
    private var managedObjectContextObjectsDidChangeTask: Task<Void, Never>?
    private var debouncerTask: Task<Void, Never>?
    private static let reloadDebounceDelay: Duration = .milliseconds(500)
    private static let extensionIdentifier = "com.slavabulgakov.fild.CallDirectoryExtension"

    init(contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        let viewContext = self.viewContext
        managedObjectContextObjectsDidChangeTask = Task { @MainActor [weak self] in
            for await changes in NotificationCenter.default
                .notifications(named: .NSManagedObjectContextObjectsDidChange, object: viewContext)
                .map(Changes.init) {
                guard let self, self.shouldReload(for: changes) else { continue }
                self.debounce(delay: Self.reloadDebounceDelay) {
                    CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: Self.extensionIdentifier) { error in
                        if let error {
                            log(JournalError.unexpected(originalError: error))
                        }
                    }
                }
            }
        }
    }

    deinit {
        managedObjectContextObjectsDidChangeTask?.cancel()
        debouncerTask?.cancel()
    }

    private func debounce(delay: Duration, action: @escaping @MainActor () -> Void) {
        debouncerTask?.cancel()
        debouncerTask = Task { @MainActor in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            action()
        }
    }

    private func shouldReload(for changes: Changes) -> Bool {
        if changes.inserted.contains(where: isPhoneNumber) {
            return true
        }
        if changes.updated.contains(where: isPhoneNumber) {
            return true
        }
        if changes.refreshed.contains(where: isPhoneNumber) {
            return true
        }
        return changes.deleted.contains(where: isPhoneNumber)
    }

    private func isPhoneNumber(_ object: NSManagedObject) -> Bool {
        object.entity.name == PhoneNumber.entity().name
    }

    private struct Changes {
        let inserted: Set<NSManagedObject>
        let updated: Set<NSManagedObject>
        let refreshed: Set<NSManagedObject>
        let deleted: Set<NSManagedObject>

        init(_ notification: NotificationCenter.Notifications.Element) {
            inserted = notification.userInfo?[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
            updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
            deleted = notification.userInfo?[NSDeletedObjectsKey] as? Set<NSManagedObject> ?? []
        }
    }
}
