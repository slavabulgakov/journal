import Combine

final class AddNoteViewCoordinator: BaseCoordinator {
    @MainActor 
    func dismiss(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }

    @MainActor 
    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never> {
        presenter.presentPicker { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        }
    }
}
