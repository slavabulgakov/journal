extension NoteViewModel {
    @MainActor
    enum Mode {
        case edit(EditNoteViewModel)

        var isEditMode: Bool {
            switch self {
            case .edit: true
            }
        }

        var title: String {
            switch self {
            case .edit(let viewModel):
                viewModel.title
            }
        }
    }
}
