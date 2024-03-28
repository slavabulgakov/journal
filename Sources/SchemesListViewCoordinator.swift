import Combine

final class SchemePickerListViewCoordinator: BaseCoordinator {
    @MainActor
    func edit(item: SchemeListItem?) -> AnyPublisher<Void, Never> {
        presenter.presentPicker { back in
            screenFactory.makeSchemeView(item, back: { back(()) })
        }
    }
}
