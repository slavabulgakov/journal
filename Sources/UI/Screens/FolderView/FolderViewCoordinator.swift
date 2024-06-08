final class FolderViewCoordinator: BaseCoordinator {
    private let onEdited: (Folder) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onEdited: @escaping (Folder) -> Void) {
        self.onEdited = onEdited
        super.init(presenter, screenFactory: screenFactory)
    }

    @MainActor
    func dismissAndReturn(_ entity: Folder) {
        presenter.dismiss(completion: { [weak self] in
            self?.onEdited(entity)
        })
    }

    @MainActor
    func dismiss() {
        presenter.dismiss()
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        presenter.presentModal(screenFactory.makePickNotesView(selectNote: onFinish))
    }
}
