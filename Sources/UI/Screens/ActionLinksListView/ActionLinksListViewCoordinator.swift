@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ actionLink: ActionLink)
    func add(onFinish: @escaping (ActionLink) -> Void)
}

extension RootCoordinator: ActionLinksListViewCoordinator {
    func show(_ actionLink: ActionLink) {
        let vc = screenFactory.makeActionLinkView(actionLink, isEditMode: true, coordinator: self)
        navigationController.pushViewController(vc, animated: true)
    }

    func add(onFinish: @escaping (ActionLink) -> Void) {
        var coordinator: ActionLinkViewCoordinator!
        coordinator = ActionLinkViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { actionLink in
            if let actionLink {
                onFinish(actionLink)
            }
            self.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
