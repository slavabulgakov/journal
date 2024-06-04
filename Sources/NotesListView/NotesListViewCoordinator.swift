import Combine

final class NotesListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
    
    @MainActor
    func addNewNote(to folder: Folder?) -> AnyPublisher<Note, Never> {
        presenter.presentPicker(make: { onAdded in
            screenFactory.makeAddNoteView(folder, onAdded: onAdded)
        })
    }
}
