final class ActionLinksListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ actionLink: ActionLink) {
        presenter.show(screenFactory.makeActionLinkView(actionLink, isEditMode: true, onAdded: { _ in }))
    }

    @MainActor 
    func add(onFinish: @escaping (ActionLink) -> Void) {
        presenter.presentModal(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }
}
