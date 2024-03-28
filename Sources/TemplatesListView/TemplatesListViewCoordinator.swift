import Combine

final class TemplatesListViewCoordinator: BaseCoordinator {
    @MainActor
    func showNotes(_ showNotesModel: TemplatesListViewModel.ShowNotesModel) {
        presenter.show(screenFactory.makeNotesView(showNotesModel.entity, shouldCreateNewNote: showNotesModel.shouldCreateNewNote))
    }

    @MainActor
    func editTemplate(_ templateListItem: TemplateListItem?) -> AnyPublisher<Template, Never> {
        presenter.presentPicker { onEdited in
            screenFactory.makeTemplateView(templateListItem, onEdited: onEdited)
        }
    }
}
