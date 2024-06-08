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

        var title: String {
            switch self {
            case .view(let viewModel):
                return viewModel.title
            case .edit(let viewModel):
                return viewModel.title
            }
        }
    }
}
