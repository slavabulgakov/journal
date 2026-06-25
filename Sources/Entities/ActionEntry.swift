import CoreData

final class ActionEntry: NSManagedObject, Managed {
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var payload: URL
    @NSManaged fileprivate(set) var noteObjectURI: String
    @NSManaged fileprivate(set) var noteTitle: String

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(created), ascending: false),
        ]
    }

    static func insert(
        into context: NSManagedObjectContext,
        title: String,
        payload: URL,
        note: Note
    ) {
        let object = ActionEntry(context: context)
        object.id = UUID()
        object.created = .now
        object.title = title
        object.payload = payload
        object.noteObjectURI = note.objectID.uriRepresentation().absoluteString
        object.noteTitle = note.title
    }

    static func makeRecentFetchRequest() -> NSFetchRequest<ActionEntry> {
        let request = makeBaseFetchRequest()
        request.fetchLimit = Constants.maxRecentActionsCount
        return request
    }

    static func pruneOlderThanLimit(_ limit: Int, in context: NSManagedObjectContext) throws(JournalError) {
        let request = makeBaseFetchRequest()
        request.fetchOffset = limit
        let outdated = try context.journal.fetch(request)
        for action in outdated {
            context.delete(action)
        }
    }
}
