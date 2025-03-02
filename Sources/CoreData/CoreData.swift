import CoreData
import Combine
import CloudKit

final class CoreData {
    let isCloudKitSyncDisabled: Bool
    let persistentContainer: NSPersistentContainer
    var viewContext: NSManagedObjectContext { persistentContainer.viewContext }
    private let fileManager: FileManager
    private let duplicatesEliminator: DuplicatesEliminator
    private let entityListenersManager: EntityListenersManager
    private let dataSyncer: DataSyncer

    @MainActor
    init(_ actor: AppActor) {
        isCloudKitSyncDisabled = Constants.isCloudKitSyncDisabledByProcessArgument || UserDefaults.appGroup.bool(forKey: Constants.isCloudKitSyncDisabled)
        fileManager = FileManager(online: !isCloudKitSyncDisabled)
        let provider = PersistentContainerProvider(fileManager, isCloudKitSyncDisabled: isCloudKitSyncDisabled, actor: actor)
        provider.setupDefaultDBIfNeeded()
        persistentContainer = provider.makePersistentContainer()
        duplicatesEliminator = DuplicatesEliminator(persistentContainer, actor: actor)
        duplicatesEliminator.start()
        entityListenersManager = EntityListenersManager.start(context: persistentContainer.viewContext)
        dataSyncer = DataSyncer(actor)
        deleteExpiredRemovedNotes()
    }

    func add(listener: any EntityListener) -> AnyCancellable {
        entityListenersManager.add(listener: listener)
    }
    
    func removeCurrentDB() throws(JournalError) {
        try fileManager.removeCurrentDB()
    }

    private func deleteExpiredRemovedNotes() {
        let interval: TimeInterval = -30 * 24 * 60 * 60
        let deleteDate = Date(timeIntervalSinceNow: interval)
        let request = Note.makeBaseFetchRequest(format: "\(Constants.deletedByUserFieldName) <= %@", args: deleteDate as CVarArg)
        do {
            try viewContext.journal.performAndWait { () throws(JournalError) in
                let notes = try viewContext.journal.fetch(request)
                for note in notes {
                    viewContext.delete(note)
                }
                try viewContext.journal.saveIfNeeded()
            }
        } catch {
            log(error)
        }
    }

    enum AppActor: String, CaseIterable {
        case mainApp
        case shareExtension
    }
}
