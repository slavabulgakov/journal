@MainActor
protocol ShareContenViewCoordinator {
    func showNotePicker(onFinish: @escaping (Note) -> Void)
    func cancel()
}
