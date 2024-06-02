import Combine

final class TemplatesListViewCoordinator: BaseCoordinator {
    @MainActor
    func showNotes(_ showNotesModel: TemplatesListViewModel.ShowNotesModel) {
    }

    @MainActor
    func editTemplate(_ template: Template?) -> AnyPublisher<Template, Never> {
        presenter.presentPicker { onEdited in
            screenFactory.makeTemplateView(template, onEdited: onEdited)
        }
    }
}
