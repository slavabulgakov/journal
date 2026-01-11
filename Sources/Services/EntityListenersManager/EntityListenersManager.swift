@preconcurrency import CoreData
import Combine

final class EntityListenersManager {
    private var listeners = [RefBox<(any EntityListener)?>]()
    private var managedObjectContextObjectsDidChangeTask: Task<Void, Never>?

    struct Changes {
        let updated: Set<NSManagedObject>
        let refreshed: Set<NSManagedObject>
        let deleted: Set<NSManagedObject>

        init(_ notification: NotificationCenter.Notifications.Element) {
            updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
            deleted = notification.userInfo?[NSDeletedObjectsKey] as? Set<NSManagedObject> ?? []
        }
    }

    @MainActor
    init(contextProvider: ContextProvider) {
        let viewContext = contextProvider.viewContext
        managedObjectContextObjectsDidChangeTask = Task { [weak self] in
            for await changes in NotificationCenter.default.notifications(named: .NSManagedObjectContextObjectsDidChange, object: viewContext).map({ Changes($0) }) {
                guard let self else { return }
                let listeners = listeners.compactMap(\.value)
                let updatedAndRefreshed = changes.updated.union(changes.refreshed)
                for managedObject in updatedAndRefreshed {
                    for listener in listeners {
                        listener.updateIfNeeded(managedObject)
                    }
                }

                for managedObject in changes.deleted {
                    for listener in listeners {
                        listener.deleteIfNeeded(managedObject)
                    }
                }
            }
        }
    }

    deinit {
        managedObjectContextObjectsDidChangeTask?.cancel()
    }

    func add(listener: any EntityListener) -> AnyCancellable {
        let box = RefBox({ [weak listener] in listener })
        listeners.append(box)
        return AnyCancellable({ [weak self] in
            if let index = self?.listeners.firstIndex(where: { $0 === box }) {
                self?.listeners.remove(at: index)
            }
        })
    }
}
