@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ actionLink: ActionLink)
    func add(onFinish: @escaping (ActionLink) -> Void)
}

extension RootCoordinator: ActionLinksListViewCoordinator {
    func show(_ actionLink: ActionLink) {
        let vc = screenFactory.makeActionLinkView(actionLink, isEditMode: true, onAdded: { _ in })
        navigationController.pushViewController(vc, animated: true)
    }

    func add(onFinish: @escaping (ActionLink) -> Void) {
        let vc = screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish)
        navigationController.presentViewController(vc)
    }
}
