final class SchemeListViewCoordinator: BaseCoordinator {
    let selectScheme: (Scheme) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, selectScheme: @escaping (Scheme) -> Void = { _ in }) {
        self.selectScheme = selectScheme
        super.init(presenter, screenFactory: screenFactory)
    }

    @MainActor
    func edit(item: Scheme?, onFinish: @escaping (_ saved: Bool) -> Void) {
        presenter.presentModal(screenFactory.makeSchemeView(item, onFinish: onFinish))
    }

    func dismiss(andPick scheme: Scheme) {
        presenter.dismiss { [weak self] in
            self?.selectScheme(scheme)
        }
    }
}
