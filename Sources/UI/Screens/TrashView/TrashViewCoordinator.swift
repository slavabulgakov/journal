final class TrashViewCoordinator: BaseCoordinator {
    @MainActor
    func show(_ note: Note) {
        presenter.show(screenFactory.makeEditNoteView(note))
    }
}
