import Combine

final class TemplatesListViewCoordinator: BaseCoordinator {
    @MainActor
    func showNotes(_ showNotesModel: TemplatesListViewModel.ShowNotesModel) {
    }

    @MainActor
    func editTemplate(_ template: Template?, onFinish: @escaping (Template) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish) { onEdited in
            screenFactory.makeTemplateView(template, onEdited: onEdited)
        }
    }
}
