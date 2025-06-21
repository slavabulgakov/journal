@MainActor
protocol ShareRootViewCoordinatorProtocol: AnyObject {
    func start()
    #if DEBUG
    func showDebugPanel()
    #endif
}
