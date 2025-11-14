import UIKit
import SwiftUI

final class ActionLinkViewCoordinator: BaseModalCoordinator2<ActionLink>, ActionLinkViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (ActionLink?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = serviceLocator.make(factory: ActionLinkViewModel.init, parameters: .add, self)
        let view = ActionLinkView(viewModel: viewModel)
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
                EmptyView()
            }
        }
    }
}
