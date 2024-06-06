final class ActionLinksListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ actionLink: ActionLink) {
        presenter.show(screenFactory.makeActionLinkView(actionLink, isEditMode: true, onAdded: { _ in }))
    }

    @MainActor 
    func add(onFinish: @escaping (ActionLink) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish, make: { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        })
    }
}
