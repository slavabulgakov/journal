enum PickedNote {
    case note(Note)
    case newNoteIn(EntityID<Folder>)
    
    var note: Note? {
        switch self {
        case .note(let note): note
        case .newNoteIn: nil
        }
    }
}
