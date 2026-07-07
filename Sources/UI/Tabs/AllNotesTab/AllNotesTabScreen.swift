enum AllNotesTabScreen: Hashable {
    case notesList(EntityID<Folder>)
    case allNotes
    case trash
    case notesFolder
}
