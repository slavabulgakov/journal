import Combine

final class ActionLinkViewCoordinator: BaseCoordinator {
    @MainActor 
    func selectScheme() -> AnyPublisher<SchemeListItem, Never> {
        presenter.presentPicker(make: screenFactory.makeSchemesListView)
    }

    @MainActor 
    func editScheme(_ schemeListItem: SchemeListItem) -> AnyPublisher<Void, Never> {
        presenter.presentPicker(make: { back in
            screenFactory.makeSchemeView(schemeListItem, back: { back(()) })
        })
    }

    @MainActor 
    func dismiss() {
        presenter.dismiss(completion: {})
    }
}
