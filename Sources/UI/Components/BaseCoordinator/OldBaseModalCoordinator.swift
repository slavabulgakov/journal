class OldBaseModalCoordinator<T>: BaseCoordinator {
    let onFinish: ((T) -> Void)

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onFinish: @escaping ((T) -> Void) = { _ in log(log: "Completion closure should be assigned", type: .error) }) {
        self.onFinish = onFinish
        super.init(presenter, screenFactory: screenFactory)
    }

    func dismissAndReturn(_ result: T) {
        presenter.dismiss {
            self.onFinish(result)
        }
    }

    func dismiss() {
        presenter.dismiss()
    }
}
