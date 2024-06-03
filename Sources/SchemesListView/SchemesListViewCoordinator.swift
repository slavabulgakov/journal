import Combine

final class SchemeListViewCoordinator: BaseCoordinator {
    @MainActor
    func edit(item: Scheme?) -> AnyPublisher<Void, Never> {
        presenter.presentPicker { back in
            screenFactory.makeSchemeView(item, back: { back(()) })
        }
    }
}
