import CoreData

actor Searcher {
    private let backgroundContext: NSManagedObjectContext
    private let folder: Folder?

    init(_ persistentContainer: NSPersistentContainer, folder: Folder?) {
        backgroundContext = persistentContainer.newBackgroundContext()
        self.folder = folder
    }

    func search(text: String) async throws -> [NSManagedObjectID] {
        var noteIDs = [NSManagedObjectID]()
        try backgroundContext.performAndWait {
            var predicates = [NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase)]
            if let folder {
                predicates.append(NSPredicate(format: "%K == %@", #keyPath(Note.folder), folder))
            }
            let request = Note.makeDefaultFetchRequest(predicates)
            let notes = try JournalError.logAsUnexpectedError(backgroundContext.fetch(request))
            noteIDs = notes.map(\.objectID)
        }
        return noteIDs
    }
}
