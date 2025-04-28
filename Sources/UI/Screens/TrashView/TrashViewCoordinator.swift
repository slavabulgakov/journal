final class TrashViewCoordinator: BaseCoordinator {
    var coordinator: NoteViewCoordinator?

    func show(_ note: Note) {
        let nc = presenter.source!.navigationController!
        coordinator = NoteViewCoordinator(navigationController: nc, screenFactory: screenFactory, presentationStyle: .show(note))
        coordinator?.start()
    }
}
