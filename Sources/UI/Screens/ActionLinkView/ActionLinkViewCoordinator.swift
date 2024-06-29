final class ActionLinkViewCoordinator: BaseCoordinator {
    private let onAdded: (ActionLink) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onAdded: @escaping (ActionLink) -> Void) {
        self.onAdded = onAdded
        super.init(presenter, screenFactory: screenFactory)
    }

    @MainActor
    func selectScheme(onFinish: @escaping (Scheme) -> Void) {
        presenter.presentModal(screenFactory.makePickSchemesListView(selectScheme: onFinish))
    }

    @MainActor 
    func editScheme(_ scheme: Scheme, onFinish: @escaping () -> Void) {
        presenter.presentModal(screenFactory.makeSchemeView(scheme, onFinish: onFinish))
    }

    @MainActor 
    func dismiss() {
        presenter.dismiss()
    }

    func dismissAndReturn(_ actionLink: ActionLink) {
        presenter.dismiss { [weak self] in
            self?.onAdded(actionLink)
        }
    }

    func editRegex(_ regex: String, onChanged: @escaping (String) -> Void) {
        presenter.presentModal(screenFactory.makeRegexView(regex: regex, onChanged: onChanged))
    }
}
