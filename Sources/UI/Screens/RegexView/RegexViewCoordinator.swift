final class RegexViewCoordinator: BaseCoordinator {
    private let onChanged: (String) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onChanged: @escaping (String) -> Void) {
        self.onChanged = onChanged
        super.init(presenter, screenFactory: screenFactory)
    }

    func dismissAndReturn(regex: String) {
        presenter.dismiss { [weak self] in
            self?.onChanged(regex)
        }
    }

    func dismiss() {
        presenter.dismiss()
    }
}
