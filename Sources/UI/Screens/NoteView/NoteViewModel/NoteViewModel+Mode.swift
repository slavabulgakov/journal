extension NoteViewModel {
    @MainActor
    enum Mode {
        case view(ViewNoteViewModel)
        case edit(EditNoteViewModel)

        var isEditMode: Bool {
            switch self {
            case .edit: true
            case .view: false
            }
        }
    }
}
