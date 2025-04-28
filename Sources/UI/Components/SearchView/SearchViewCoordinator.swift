final class SearchViewCoordinator: BaseCoordinator {
    var coordinator: NoteViewCoordinator?
    
    func showNote(_ note: Note) {
        let nc = presenter.source!.navigationController!
        coordinator = NoteViewCoordinator(navigationController: nc, screenFactory: screenFactory, presentationStyle: .show(note))
        coordinator?.start()
    }
}
