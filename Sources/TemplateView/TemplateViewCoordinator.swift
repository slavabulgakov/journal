@MainActor
protocol TemplateViewCoordinator {
    func back(_ completion: @escaping () -> Void)
    func addActionLink(onFinish: @escaping (ActionLink) -> Void)
}

final class TemplateViewCoordinatorImplementation: BaseCoordinator, TemplateViewCoordinator {
    @MainActor
    func back(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }

    @MainActor
    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish) { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        }
    }
}

final class TemplateViewCoordinatorMock: TemplateViewCoordinator {
    func back(_ completion: @escaping () -> Void) {}
    
    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {}
}
