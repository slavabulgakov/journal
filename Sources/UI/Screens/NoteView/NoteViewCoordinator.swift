import Foundation

final class NoteViewCoordinator: BaseModalCoordinator<Note> {
    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        presenter.present(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }

    func showFile(_ url: URL) -> Void {
        presenter.present(screenFactory.makeQuickLookPreviewController(url: url), withNavigationController: false)
    }

    func showDataExtractor(actionLink: ActionLink, data: Data, onFill: @escaping ([String: String]) -> Void) {
        presenter.present(screenFactory.makeDataExtractorView(actionLink: actionLink, data: data, onFill: onFill))
    }
}
