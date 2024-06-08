final class NotesListViewCoordinator: BaseCoordinator {
    private let selectNote: (Note) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, selectNote: @escaping (Note) -> Void = { _ in }) {
        self.selectNote = selectNote
        super.init(presenter, screenFactory: screenFactory)
    }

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

    func dismiss(_ note: Note) {
        presenter.dismiss { [weak self] in
            self?.selectNote(note)
        }
    }
}
