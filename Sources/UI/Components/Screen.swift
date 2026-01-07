import CoreData

enum Screen: Hashable {
    case foldersList
    case actionLinks
    case actionLink(Entity<ActionLink>)
    case trash
    case notesList(Entity<Folder>)
    case allNotes
    case notesFolder
    case note(Entity<Note>)
    case transformConfigView
    #if DEBUG
    case debugPerformanceView
    case debugDuplicationView
    #endif

    @MainActor
    struct Entity<T: NSManagedObject>: Hashable {
        let id: NSManagedObjectID

        init(_ entity: T) {
            id = entity.objectID
        }

        func object(from serviceLocator: ServiceLocator) -> T {
            let viewContext = serviceLocator.get(ContextProvider.self).viewContext
            return viewContext.object(with: id) as! T
        }
    }
}
