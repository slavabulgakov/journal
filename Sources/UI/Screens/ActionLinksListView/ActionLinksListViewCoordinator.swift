final class ActionLinksListViewCoordinator: BaseCoordinator {
    @MainActor 
    func show(_ actionLink: ActionLinkModel) {
        presenter.show(screenFactory.makeActionLinkView(actionLink, isEditMode: true, onAdded: { _ in }))
    }

    @MainActor 
    func add(onFinish: @escaping (ActionLinkModel) -> Void) {
        presenter.present(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }
}
