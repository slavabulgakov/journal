import Combine
import Foundation

final class NoteViewCoordinator: BaseCoordinator {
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

    @MainActor
    func showFile(_ url: URL) -> Void {
        presenter.present(screenFactory.makeQuickLookPreviewController(url: url))
    }
}
