@preconcurrency import CoreData
import Combine

@MainActor
final class EntityListenersManager {
    private var listeners = [RefBox<(AnyEntityListener)?>]()
    private var task: Task<Void, Never>?

    static func start(context: NSManagedObjectContext) -> EntityListenersManager {
        EntityListenersManager(context: context)
    }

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

    private init(context: NSManagedObjectContext) {
        task = Task {
            for await changes in NotificationCenter.default.notifications(named: .NSManagedObjectContextObjectsDidChange, object: context).map({ Changes($0) }) {
                let listeners = self.listeners.compactMap(\.value)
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
        task?.cancel()
    }

    func add(listener: AnyEntityListener) -> AnyCancellable {
        let box = RefBox({ [weak listener] in listener })
        listeners.append(box)
        return AnyCancellable({ [weak self] in
            if let index = self?.listeners.firstIndex(where: { $0 === box }) {
                self?.listeners.remove(at: index)
            }
        })
    }
}
