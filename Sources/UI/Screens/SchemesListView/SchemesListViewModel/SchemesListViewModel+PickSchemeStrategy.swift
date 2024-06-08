import Combine

extension SchemesListViewModel {
    final class PickSchemeStrategy: SchemesListStrategy {
        private let coordinator: SchemeListViewCoordinator

        init(coordinator: SchemeListViewCoordinator) {
            self.coordinator = coordinator
        }

        func tap(_ scheme: Scheme, onFinish: @escaping () -> Void) {
            coordinator.dismissAndReturn(scheme)
        }
    }
}
