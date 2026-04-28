@MainActor
protocol ImportContentViewCoordinatorProtocol: AnyObject {
    var serviceLocator: ServiceLocator { get }
    var container: ImportContentContainer { get }
    var coordinator: ImportContentContainerCoordinator? { get set }
    func showContent()
}

extension ImportContentViewCoordinatorProtocol {
    func showContent() {
        let externalContent: ExternalContent = serviceLocator.get()
        if externalContent.hasContentConforming(to: FildRequest()) {
            coordinator = serviceLocator.make(factory: ImportCustomFieldDefinitionsViewCoordinator.init, parameters: container)
        } else {
            coordinator = ImportFieldsViewCoordinator(container, serviceLocator: serviceLocator)
        }
        coordinator?.start()
    }
}
