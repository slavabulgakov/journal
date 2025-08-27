enum PickedNote {
    case note(Note)
    case newNoteIn(Folder)
    
    var note: Note? {
        switch self {
        case .note(let note): note
        case .newNoteIn: nil
        }
    }
}
