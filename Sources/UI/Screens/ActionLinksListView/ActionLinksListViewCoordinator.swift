final class ActionLinksListViewCoordinator: BaseCoordinator {
    func show(_ actionLink: ActionLink) {
        presenter.show(screenFactory.makeActionLinkView(actionLink, isEditMode: true, onAdded: { _ in }))
    }

    func add(onFinish: @escaping (ActionLink) -> Void) {
        presenter.present(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }
}
