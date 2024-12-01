final class TrashViewCoordinator: BaseCoordinator {
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
}
