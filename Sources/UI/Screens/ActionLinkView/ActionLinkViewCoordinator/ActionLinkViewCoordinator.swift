import SwiftUI

final class ActionLinkViewCoordinator: BaseModalCoordinator<ActionLink>, ActionLinkViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (ActionLink?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let view = serviceLocator.make(factory: ActionLinkView.init, parameters: .add, self)
        super.start(view: view) { screen in
            switch screen {
            case .transformConfigView(let transformConfig, let onTransformConfigChange):
                let viewModel = TransformConfigViewModel(
                    coordinator: self,
                    transformConfig: transformConfig,
                    onTransformConfigChange: onTransformConfigChange
                )
                TransformConfigView(viewModel: viewModel)
            default:
                UnexpectedScreen(screen)
            }
        }
    }
}
