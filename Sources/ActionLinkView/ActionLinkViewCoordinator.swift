import Combine

final class ActionLinkViewCoordinator: BaseCoordinator {
    @MainActor 
    func selectScheme() -> AnyPublisher<Scheme, Never> {
        presenter.presentPicker(make: screenFactory.makePickSchemesListView)
    }

    @MainActor 
    func editScheme(_ scheme: Scheme) -> AnyPublisher<Void, Never> {
        presenter.presentPicker(make: { back in
            screenFactory.makeSchemeView(scheme, back: { back(()) })
        })
    }

    @MainActor 
    func dismiss() {
        presenter.dismiss(completion: {})
    }
}
