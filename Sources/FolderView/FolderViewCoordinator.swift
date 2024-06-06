final class FolderViewCoordinator: BaseCoordinator {
    private let onEdited: (Folder) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onEdited: @escaping (Folder) -> Void) {
        self.onEdited = onEdited
        super.init(presenter, screenFactory: screenFactory)
    }

    @MainActor
    func dismiss(_ entity: Folder) {
        presenter.dismiss(completion: { [weak self] in
            self?.onEdited(entity)
        })
    }

    @MainActor
    func dismiss() {
        presenter.dismiss()
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish) { onPicked in
            screenFactory.makePickNotesView(selectNote: onPicked)
        }
    }
}
