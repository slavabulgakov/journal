import CoreData

final class ActionEntry: NSManagedObject, Managed {
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var payload: URL
    @NSManaged fileprivate(set) var note: Note?
    @NSManaged fileprivate(set) var noteTitle: String
    private static let maxRecentActionsCount = 100

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(created), ascending: false),
        ]
    }

    static func saveRecentAction(
        into context: NSManagedObjectContext,
        title: String,
        payload: URL,
        note: Note?,
        noteTitle: String
    ) {
        do throws(JournalError) {
            try deleteExceedingLimit(in: context)
            insert(into: context, title: title, payload: payload, note: note, noteTitle: noteTitle)
            try context.journal.saveOrRollback()
        } catch {
            log(error)
        }
    }

    private static func insert(
        into context: NSManagedObjectContext,
        title: String,
        payload: URL,
        note: Note?,
        noteTitle: String
    ) {
        let object = ActionEntry(context: context)
        object.created = .now
        object.title = title
        object.payload = payload
        object.note = note
        object.noteTitle = noteTitle
    }

    private static func deleteExceedingLimit(in context: NSManagedObjectContext) throws(JournalError) {
        let request = ActionEntry.makeBaseFetchRequest()
        request.fetchOffset = maxRecentActionsCount
        let outdated = try context.journal.fetch(request)
        for action in outdated {
            context.delete(action)
        }
    }

    static func makeRecentFetchRequest() -> NSFetchRequest<ActionEntry> {
        let request = makeBaseFetchRequest()
        request.fetchLimit = maxRecentActionsCount
        return request
    }
}
