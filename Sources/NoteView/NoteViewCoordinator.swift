import Combine
import Foundation

final class NoteViewCoordinator: BaseCoordinator {
    func dismiss(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }

    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never> {
        presenter.presentPicker { onAdded in
            screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
        }
    }

    func showFile(_ url: URL) -> Void {
        presenter.present(screenFactory.makeQuickLookPreviewController(url: url))
    }
}
