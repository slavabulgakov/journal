import CoreData

actor Searcher<Factory: SearchNotesFetchRequestFactory> {
    private let backgroundContext: NSManagedObjectContext
    private let factory: Factory

    init(_ persistentContainer: NSPersistentContainer, factory: Factory) {
        backgroundContext = persistentContainer.newBackgroundContext()
        self.factory = factory
    }

    func search(text: String) async throws(JournalError) -> [NSManagedObjectID] {
        var noteIDs = [NSManagedObjectID]()
        try backgroundContext.journal.performAndWait { () throws(JournalError) in
            let notes = try backgroundContext.journal.fetch(factory.makeFetchRequest(text: text))
            noteIDs = notes.map(\.objectID)
        }
        return noteIDs
    }
}
