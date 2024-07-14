final class NotesListViewCoordinator: BaseModalCoordinator<Note> {
    @MainActor
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
    
    @MainActor
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        presenter.present(screenFactory.makeAddNoteView(folder, onAdded: onFinish))
    }
}
