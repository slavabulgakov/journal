import Foundation
import CallKit
import CoreData

@MainActor
final class PhoneNumbersCallDirectoryReloader {
    private var managedObjectContextObjectsDidChangeTask: Task<Void, Never>?
    private var debouncerTask: Task<Void, Never>?
    private static let reloadDebounceDelay: Duration = .milliseconds(500)
    private static let extensionIdentifier = "com.slavabulgakov.fild.CallDirectoryExtension"

    init(contextProvider: ContextProvider) {
        let viewContext = contextProvider.viewContext
        managedObjectContextObjectsDidChangeTask = Task { [weak self] in
            for await changes in NotificationCenter.default
                .notifications(named: .NSManagedObjectContextObjectsDidChange, object: viewContext)
                .map(Changes.init) {
                guard let self, self.shouldReload(for: changes) else { continue }
                debounce(task: &self.debouncerTask, delay: Self.reloadDebounceDelay) { [weak self] in
                    guard let self else { return }
                    await self.reloadExtension()
                }
            }
        }
    }

    deinit {
        managedObjectContextObjectsDidChangeTask?.cancel()
        debouncerTask?.cancel()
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

    private func shouldReload(for changes: Changes) -> Bool {
        changes.inserted.contains(where: isPhoneNumber)
            || changes.updated.contains(where: isRelevantPhoneNumberUpdate)
    }

    private func isPhoneNumber(_ object: NSManagedObject) -> Bool {
        object.entity.name == PhoneNumber.entity().name
    }

    private func isRelevantPhoneNumberUpdate(_ object: NSManagedObject) -> Bool {
        guard isPhoneNumber(object) else { return false }
        let changedKeys = object.changedValuesForCurrentEvent().keys
        return changedKeys.contains(#keyPath(PhoneNumber.title))
            || changedKeys.contains(#keyPath(PhoneNumber.isRemoved))
    }

    private struct Changes {
        let inserted: Set<NSManagedObject>
        let updated: Set<NSManagedObject>

        init(_ notification: NotificationCenter.Notifications.Element) {
            inserted = notification.userInfo?[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
            updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
        }
    }
}
