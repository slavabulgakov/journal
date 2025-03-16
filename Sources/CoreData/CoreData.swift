import CoreData
import Combine
import CloudKit

final class CoreData {
    let currentAuthor: TransactionAuthor
    var contextProvider: ContextProvider {
        ContextProvider(currentAuthor: currentAuthor, persistentContainer: persistentContainer)
    }
    private let persistentContainer: NSPersistentContainer
    private let entityListenersManager: EntityListenersManager

    @MainActor
    init(_ currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer, entityListenersManager: EntityListenersManager) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
        self.entityListenersManager = entityListenersManager
        deleteExpiredRemovedNotes()
    }

    func add(listener: any EntityListener) -> AnyCancellable {
        entityListenersManager.add(listener: listener)
    }
    
    private func deleteExpiredRemovedNotes() {
        let interval: TimeInterval = -30 * 24 * 60 * 60
        let deleteDate = Date(timeIntervalSinceNow: interval)
        let request = Note.makeBaseFetchRequest(format: "\(Constants.deletedByUserFieldName) <= %@", args: deleteDate as CVarArg)
        let viewContext = persistentContainer.viewContext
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
}
