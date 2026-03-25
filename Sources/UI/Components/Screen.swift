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
    case debugPerformanceView
    case debugDuplicationView
}
