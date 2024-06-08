final class ActionLinkViewCoordinator: BaseCoordinator {
    @MainActor 
    func selectScheme(onFinish: @escaping (Scheme) -> Void) {
        presenter.presentModal(screenFactory.makePickSchemesListView(selectScheme: onFinish))
    }

    @MainActor 
    func editScheme(_ scheme: Scheme, onFinish: @escaping (Bool) -> Void) {
        presenter.presentModal(screenFactory.makeSchemeView(scheme, onFinish: onFinish))
    }

    @MainActor 
    func dismiss() {
        presenter.dismiss(completion: {})
    }
}
