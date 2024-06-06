final class NotesListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
    
    @MainActor
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish, make: { onAdded in
            screenFactory.makeAddNoteView(folder, onAdded: onAdded)
        })
    }
}
