import CoreData
import Combine
import CloudKit

final class CoreData {
    let currentAuthor: TransactionAuthor
    var contextProvider: ContextProvider {
        ContextProvider(currentAuthor: currentAuthor, persistentContainer: persistentContainer)
    }
    private let persistentContainer: NSPersistentContainer

    @MainActor
    init(_ currentAuthor: TransactionAuthor, persistentContainer: NSPersistentContainer) {
        self.currentAuthor = currentAuthor
        self.persistentContainer = persistentContainer
    }
}
