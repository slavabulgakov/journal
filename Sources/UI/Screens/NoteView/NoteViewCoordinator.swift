import Foundation

final class NoteViewCoordinator: BaseModalCoordinator<Note> {
    private var coordinator: ImportDataCoordinator?
    
    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        presenter.present(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }

    func showFile(_ url: URL) -> Void {
        presenter.present(screenFactory.makeQuickLookPreviewController(url: url), withNavigationController: false)
    }

    func showDataExtractor(actionLink: ActionLink, data: Data, onFill: @escaping ([String: String]) -> Void) {
        let nc = presenter.source!.navigationController! // будет исправлено в https://trello.com/c/ftciIFHE
        coordinator = ImportDataCoordinator(navigationController: nc, screenFactory: screenFactory, actionLink: actionLink, data: data, onFinish: { [weak self] in
            onFill($0)
            self?.coordinator = nil
        })
        coordinator?.start()
    }
}
