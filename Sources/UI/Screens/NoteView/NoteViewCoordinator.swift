import Foundation

final class NoteViewCoordinator: BaseCoordinator {
    private let onAdded: (Note) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onAdded: @escaping (Note) -> Void = { _ in }) {
        self.onAdded = onAdded
        super.init(presenter, screenFactory: screenFactory)
    }

    func dismiss() {
        presenter.dismiss()
    }

    func dismissAndReturn(_ note: Note) {
        presenter.dismiss { [weak self] in
            self?.onAdded(note)
        }
    }

    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        presenter.presentModal(screenFactory.makeActionLinkView(nil, isEditMode: false, onAdded: onFinish))
    }

    func showFile(_ url: URL) -> Void {
        presenter.present(screenFactory.makeQuickLookPreviewController(url: url))
    }

    func showDataExtractor(regexes: [String], requiredVariables: [String], onFill: @escaping ([String: String]) -> Void) {
        presenter.presentModal(screenFactory.makeDataExtractorView(regexes: regexes, requiredVariables: requiredVariables, onFill: onFill))
    }
}
