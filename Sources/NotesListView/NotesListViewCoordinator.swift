import Combine

final class NotesListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
    
    @MainActor
    func addNewNote(_ template: Template) -> AnyPublisher<Note, Never> {
        presenter.presentPicker(make: { onAdded in
            screenFactory.makeAddNoteView(template, onAdded: onAdded)
        })
    }
    
    @MainActor 
    func back() {
        presenter.back()
    }
}
