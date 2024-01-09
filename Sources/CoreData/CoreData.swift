import CoreData
import Combine
import CloudKit

final class CoreData {
    let isCloudKitSyncDisabled: Bool
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }
    private let fileManager: FileManager
    private let duplicatesEliminator: DuplicatesEliminator
    private var persistentContainer: NSPersistentContainer
    private var listeners = [RefBox<(AnyEntityListener)?>]()
    private static let isCloudKitSyncDisabled: Bool = {
        Constants.isCloudKitSyncDisabledByProcessArgument ||
        UserDefaults.appGroup.bool(forKey: Constants.isCloudKitSyncDisabled)
    }()
    
    static func inFileSystem() -> CoreData {
        let isCloudKitSyncDisabled = CoreData.isCloudKitSyncDisabled
        let fileManager = FileManager(online: !isCloudKitSyncDisabled)
        let provider = PersistentContainerProvider(fileManager: fileManager, isCloudKitSyncDisabled: isCloudKitSyncDisabled)
        provider.setupDefaultDBIfNeeded()
        let persistentContainer = provider.makePersistentContainer()
        return CoreData(persistentContainer: persistentContainer, isCloudKitSyncDisabled: isCloudKitSyncDisabled, fileManager: fileManager)
    }
    
    static func inMemory() -> CoreData {
        fatalError()
    }

    private init(persistentContainer: NSPersistentContainer, isCloudKitSyncDisabled: Bool, fileManager: FileManager) {
        self.persistentContainer = persistentContainer
        self.isCloudKitSyncDisabled = isCloudKitSyncDisabled
        self.fileManager = fileManager
        
        duplicatesEliminator = DuplicatesEliminator.start(persistentContainer)
        
        NotificationCenter.default.addObserver(forName: .NSManagedObjectContextObjectsDidChange, object: viewContext, queue: nil) { [weak self] notification in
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
    
    func removeCurrentDB() throws {
        try fileManager.removeCurrentDB()
    }
}
