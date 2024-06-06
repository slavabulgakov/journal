final class SchemeViewCoordinator: BaseCoordinator {
    private let onFinish: (_ saved: Bool) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onFinish: @escaping (_: Bool) -> Void) {
        self.onFinish = onFinish
        super.init(presenter, screenFactory: screenFactory)
    }

    func dismiss(saved: Bool) {
        presenter.dismiss { [weak self] in
            self?.onFinish(saved)
        }
    }
}
