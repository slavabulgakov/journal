final class SchemeViewCoordinator: BaseCoordinator {
    private let onFinish: () -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        super.init(presenter, screenFactory: screenFactory)
    }

    func dismissAndCallback() {
        presenter.dismiss { [weak self] in
            self?.onFinish()
        }
    }

    func dismiss() {
        presenter.dismiss()
    }
}
