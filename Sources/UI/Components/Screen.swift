import CoreData

enum Screen: Hashable {
    case foldersList
    case actionLinks
    case actionLink(EntityID<ActionLink>)
    case trash
    case notesList(EntityID<Folder>)
    case allNotes
    case notesFolder
    case note(EntityID<Note>)
    case transformConfigView
    case debugPerformanceView
    case debugDuplicationView
}
