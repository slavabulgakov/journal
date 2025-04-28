final class NotesListViewCoordinator: BaseModalCoordinator<Note> {
    var childCoordinators = [AnyObject]()

    func show(_ note: Note) {
        let nc = presenter.source!.navigationController!
        let coordinator = NoteViewCoordinator(navigationController: nc, screenFactory: screenFactory, presentationStyle: .show(note))
        coordinator.start()
        childCoordinators.append(coordinator)
    }
    
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        var coordinator: NoteViewCoordinator!
        let nc = presenter.source!.navigationController!
        let presentationStyle = NoteViewCoordinator.PresentationStyle.add(folder: folder) { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
        }
        coordinator = NoteViewCoordinator(navigationController: nc, screenFactory: screenFactory, presentationStyle: presentationStyle)
        coordinator.start()
    }
}
