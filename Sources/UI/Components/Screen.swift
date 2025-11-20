import CoreData

enum Screen: Hashable {
    case foldersList
    case actionLinks
    case actionLink(NSManagedObjectID)
    case trash
    case notesList(NSManagedObjectID)
    case allNotes
    case notesFolder
    case note(NSManagedObjectID)
    case transformConfigView
    #if DEBUG
    case debugPerfomanceView
    case debugDuplicationView
    #endif
}
