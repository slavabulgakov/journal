import Combine
import Foundation

final class EditNoteViewCoordinator: BaseCoordinator {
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
