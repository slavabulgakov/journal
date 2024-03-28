import Combine

@MainActor
protocol TemplateViewCoordinator {
    func back(_ completion: @escaping () -> Void)
    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never>
}

final class TemplateViewCoordinatorImplementation: BaseCoordinator, TemplateViewCoordinator {
    @MainActor
    func back(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }

    @MainActor
    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never> {
        presenter.presentPicker { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        }
    }
}

final class TemplateViewCoordinatorMock: TemplateViewCoordinator {
    func back(_ completion: @escaping () -> Void) {}
    
    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never> {
        Empty().eraseToAnyPublisher()
    }
}
