import CoreData
import Combine
import CloudKit

final class CoreData {
    let isCloudKitSyncDisabled: Bool
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }
    private let fileManager: FileManager
    private let duplicatesEliminator: DuplicatesEliminator
    private let persistentContainer: NSPersistentContainer
    private let entityListenersManager: EntityListenersManager
    
    @MainActor
    init() {
        isCloudKitSyncDisabled = Constants.isCloudKitSyncDisabledByProcessArgument || UserDefaults.appGroup.bool(forKey: Constants.isCloudKitSyncDisabled)
        fileManager = FileManager(online: !isCloudKitSyncDisabled)
        let provider = PersistentContainerProvider(fileManager, isCloudKitSyncDisabled: isCloudKitSyncDisabled)
        provider.setupDefaultDBIfNeeded()
        persistentContainer = provider.makePersistentContainer()
        duplicatesEliminator = DuplicatesEliminator.start(persistentContainer)
        entityListenersManager = EntityListenersManager.start(context: persistentContainer.viewContext)
    }

    @MainActor 
    func add(listener: AnyEntityListener) -> AnyCancellable {
        entityListenersManager.add(listener: listener)
    }
    
    func removeCurrentDB() throws {
        try fileManager.removeCurrentDB()
    }
}
