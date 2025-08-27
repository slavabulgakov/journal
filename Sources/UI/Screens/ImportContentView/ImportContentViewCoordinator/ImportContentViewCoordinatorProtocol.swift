@MainActor
protocol ImportContentViewCoordinatorProtocol: AnyObject {
    var serviceLocator: ServiceLocator { get }
    var сontainer: ImportContentContainer { get }
    var coordinator: ImportContentContainerCoordinator? { get set }
    func showContent()
}

extension ImportContentViewCoordinatorProtocol {
    func showContent() {
        let externalContent: ExternalContent = serviceLocator.get()
        if externalContent.hasContentConforming(to: FildRequest()) {
            coordinator = serviceLocator.make(factory: ImportActionLinkViewCoordinator.init, parameters: сontainer)
        } else {
            coordinator = ImportFieldsViewCoordinator(сontainer, screenFactory: .init(serviceLocator))
        }
        coordinator?.start()
    }
}
