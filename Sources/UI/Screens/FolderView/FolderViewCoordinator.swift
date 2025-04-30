final class FolderViewCoordinator: BaseModalCoordinator<Folder> {
    var coordinator: NotesListViewCoordinator?

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        let nc = presenter.source!.navigationController!
        coordinator = NotesListViewCoordinator(navigationController: nc, screenFactory: screenFactory, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.coordinator = nil
        })
        coordinator?.start()
    }
}
