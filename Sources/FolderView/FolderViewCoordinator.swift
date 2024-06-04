import Combine

final class FolderViewCoordinator: BaseCoordinator {

    @MainActor
    func back(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }

    func showTemplatePicker() -> AnyPublisher<Note, Never> {
        presenter.presentPicker { onPicked in
            screenFactory.makePickNotesView(selectNote: onPicked)
        }
    }
}
