import Combine

final class ActionLinksListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ actionLink: ActionLink) {
        presenter.show(screenFactory.makeActionLinkView(actionLink, isEditMode: true, onAdded: { _ in }))
    }

    @MainActor 
    func add() -> AnyPublisher<ActionLink, Never> {
        presenter.presentPicker(make: { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        })
    }
}
