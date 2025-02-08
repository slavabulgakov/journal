import CoreData

actor Searcher {
    private let backgroundContext: NSManagedObjectContext
    private let folder: Folder?

    init(_ persistentContainer: NSPersistentContainer, folder: Folder?) {
        backgroundContext = persistentContainer.newBackgroundContext()
        self.folder = folder
    }

    func search(text: String) async -> [NSManagedObjectID] {
        var noteIDs = [NSManagedObjectID]()
        backgroundContext.performAndWait {
            var predicates = [NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase)]
            if let folder {
                predicates.append(NSPredicate(format: "%K == %@", #keyPath(Note.folder), folder))
            }
            let request = Note.makeDefaultFetchRequest(predicates)
            let notes = backgroundContext.assertable.entities(request)
            noteIDs = notes.map(\.objectID)
        }
        return noteIDs
    }
}
