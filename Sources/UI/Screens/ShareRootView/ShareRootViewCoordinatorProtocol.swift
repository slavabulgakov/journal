@MainActor
protocol ShareRootViewCoordinatorProtocol: AnyObject {
    var serviceLocator: ServiceLocator { get }
    var shareContentContainer: ShareContentContainer { get }
    var coordinator: ShareContentContainerCoordinator? { get set }
    func showContent()
}

extension ShareRootViewCoordinatorProtocol {
    func showContent() {
        let externalContent: ExternalContent = serviceLocator.get()
        if externalContent.hasContentConforming(to: FildRequest()) {
            coordinator = serviceLocator.make(factory: ShareActionLinkViewCoordinator.init, parameters: shareContentContainer)
        } else {
            coordinator = ShareContentViewCoordinator(shareContentContainer, screenFactory: .init(serviceLocator))
        }
        coordinator?.start()
    }
}
