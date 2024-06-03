import Combine

extension SchemesListViewModel {
    final class EditSchemeStrategy: SchemesListStrategy {
        private let coordinator: SchemeListViewCoordinator

        init(coordinator: SchemeListViewCoordinator) {
            self.coordinator = coordinator
        }

        func tap(_ scheme: Scheme) -> AnyPublisher<Void, Never> {
            coordinator.edit(item: scheme)
        }
    }
}
