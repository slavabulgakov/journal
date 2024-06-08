import Combine

extension SchemesListViewModel {
    final class PickSchemeStrategy: SchemesListStrategy {
        private let coordinator: SchemeListViewCoordinator

        init(coordinator: SchemeListViewCoordinator) {
            self.coordinator = coordinator
        }

        func tap(_ scheme: Scheme, onFinish: @escaping (_ saved: Bool) -> Void) {
            coordinator.dismiss(andPick: scheme)
        }
    }
}
