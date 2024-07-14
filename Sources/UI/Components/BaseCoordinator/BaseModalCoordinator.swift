class BaseModalCoordinator<T>: BaseCoordinator {
    let onFinish: ((T) -> Void)?

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onFinish: ((T) -> Void)? = nil) {
        self.onFinish = onFinish
        super.init(presenter, screenFactory: screenFactory)
    }

    func dismissAndReturn(_ result: T) {
        guard let onFinish = onFinish else {
            log(log: "onFinish should set before", type: .error)
            return
        }
        presenter.dismiss {
            onFinish(result)
        }
    }

    func dismiss() {
        presenter.dismiss()
    }
}
