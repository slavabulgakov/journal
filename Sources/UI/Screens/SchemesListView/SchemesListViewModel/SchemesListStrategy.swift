
@MainActor
protocol SchemesListStrategy {
    func tap(_ scheme: Scheme, onFinish: @escaping () -> Void)
}
