enum PickedNote {
    case note(EntityID<Note>)
    case newNoteIn(EntityID<Folder>)
    
    var note: EntityID<Note>? {
        switch self {
        case .note(let note): note
        case .newNoteIn: nil
        }
    }
}
