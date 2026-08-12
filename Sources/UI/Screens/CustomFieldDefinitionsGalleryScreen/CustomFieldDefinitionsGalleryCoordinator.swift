import UIKit

final class CustomFieldDefinitionsGalleryCoordinator: EmptyRouteModalCoordinator<Void> {
    var childCoordinators = [AnyObject]()
    let serviceLocator: ServiceLocator

    init(_ viewController: UIViewController, onFinish: @escaping (Void?) -> Void, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let analytics: AnalyticsManagerProtocol = serviceLocator.get()
        analytics.track(.screenOpened(.customFieldDefinitionsGallery))
        super.start(view: CustomFieldDefinitionsGalleryScreen(coordinator: self))
    }

    func showImportContentView(_ externalContent: any ExternalContent) {
        var coordinator: ImportContentViewCoordinator!
        let onFinish: () -> Void = { [weak self] in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        }
        let serviceLocator = serviceLocator.newScope { sm in
            sm.register(service: externalContent as ExternalContent)
        }
        coordinator = serviceLocator.make(factory: ImportContentViewCoordinator.init, parameters: viewController, onFinish)
        self.childCoordinators.append(coordinator)
        coordinator.start()
    }
}
