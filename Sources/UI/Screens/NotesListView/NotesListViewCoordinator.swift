final class NotesListViewCoordinator: BaseModalCoordinator<Note> {
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
    
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        presenter.present(screenFactory.makeAddNoteView(folder, onAdded: onFinish))
    }
}
