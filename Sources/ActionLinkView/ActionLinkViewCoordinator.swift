final class ActionLinkViewCoordinator: BaseCoordinator {
    @MainActor 
    func selectScheme(onFinish: @escaping (Scheme) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish, make: screenFactory.makePickSchemesListView)
    }

    @MainActor 
    func editScheme(_ scheme: Scheme, onFinish: @escaping (Bool) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish, make: { back in
            screenFactory.makeSchemeView(scheme, back: back)
        })
    }

    @MainActor 
    func dismiss() {
        presenter.dismiss(completion: {})
    }
}
