extension NotesListViewCoordinatorProtocol {
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        var coordinator: NoteViewCoordinator!
        coordinator = NoteViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, folder: folder, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
