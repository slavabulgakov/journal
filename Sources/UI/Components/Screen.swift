import CoreData

enum Screen: Hashable {
    case foldersList
    case customFieldDefinitions
    case recentActions
    case callerIDSettings
    case customFieldDefinition(EntityID<CustomFieldDefinition>)
    case trash
    case notesList(EntityID<Folder>)
    case allNotes
    case notesFolder
    case note(EntityID<Note>)
    case debugPerformanceView
    case debugDuplicationView
}
