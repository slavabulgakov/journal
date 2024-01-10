import CoreData
import Combine

final class EntityListenersManager {
    private var listeners = [RefBox<(AnyEntityListener)?>]()
    
    static func start(context: NSManagedObjectContext) -> EntityListenersManager {
        EntityListenersManager(context: context)
    }
    
    private init(context: NSManagedObjectContext) {
        NotificationCenter.default.addObserver(forName: .NSManagedObjectContextObjectsDidChange, object: context, queue: nil) { [weak self] notification in
            guard let self = self else { return }
            let listeners = self.listeners.compactMap(\.value)
            let updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            let refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
            let updatedAndRefreshed = updated.union(refreshed)
            for managedObject in updatedAndRefreshed {
                for listener in listeners {
                    listener.updateIfNeeded(managedObject)
                }
            }

            let deleted = notification.userInfo?[NSDeletedObjectsKey] as? Set<NSManagedObject> ?? []
            for managedObject in deleted {
                for listener in listeners {
                    listener.deleteIfNeeded(managedObject)
                }
            }
        }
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
