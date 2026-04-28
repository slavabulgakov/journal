import SwiftUI

final class CustomFieldDefinitionViewCoordinator: BaseModalCoordinator<CustomFieldDefinition>, CustomFieldDefinitionViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (CustomFieldDefinition?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let view = serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .add, self)
        super.start(view: view) { [serviceLocator] screen in
            switch screen {
            case .transformConfigView:
                let viewModel = serviceLocator.make(factory: TransformConfigViewModel.init, parameters: self)
                TransformConfigView(viewModel: viewModel)
            default:
                UnexpectedScreen(screen)
            }
        }
    }
}
