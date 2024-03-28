import Combine

final class ActionLinksListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ item: ActionLinksListItem) {
        presenter.show(screenFactory.makeActionLinkView(item, isEditMode: true, onAdded: { _ in }))
    }

    @MainActor 
    func add() -> AnyPublisher<ActionLinksListItem, Never> {
        presenter.presentPicker(make: { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        })
    }
}
