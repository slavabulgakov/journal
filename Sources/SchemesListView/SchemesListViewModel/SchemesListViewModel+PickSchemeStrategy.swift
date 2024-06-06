import Combine

extension SchemesListViewModel {
    final class PickSchemeStrategy: SchemesListStrategy {
        private let selectScheme: (Scheme) -> Void

        init(selectScheme: @escaping (Scheme) -> Void) {
            self.selectScheme = selectScheme
        }

        func tap(_ scheme: Scheme, onFinish: @escaping (_ saved: Bool) -> Void) {
            selectScheme(scheme)
        }
    }
}
