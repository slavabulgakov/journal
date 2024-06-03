import Combine

@MainActor
protocol SchemesListStrategy {
    func tap(_ scheme: Scheme) -> AnyPublisher<Void, Never>
}
