import Foundation

final class NoteViewCoordinator: BaseCoordinator {
    func dismiss(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }

    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        presenter.presentModal(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }

    func showFile(_ url: URL) -> Void {
        presenter.present(screenFactory.makeQuickLookPreviewController(url: url))
    }
}
