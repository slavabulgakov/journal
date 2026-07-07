import SwiftUI

final class CustomFieldDefinitionViewCoordinator: EmptyRouteModalCoordinator<CustomFieldDefinition>, CustomFieldDefinitionViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (CustomFieldDefinition?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let view = serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .add, self)
        super.start(view: view)
    }
}
