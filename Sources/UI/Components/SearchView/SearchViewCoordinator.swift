final class SearchViewCoordinator: BaseCoordinator {
    func showNote(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
}
