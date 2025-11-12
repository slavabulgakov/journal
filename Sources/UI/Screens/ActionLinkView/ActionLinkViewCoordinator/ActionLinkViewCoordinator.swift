import UIKit
import SwiftUI

final class ActionLinkViewCoordinator: BaseModalCoordinator2<ActionLink>, ActionLinkViewCoordinatorProtocol {
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()

    init(screenFactory: ScreenFactory, viewController: UIViewController, onFinish: @escaping (ActionLink?) -> Void) {
        self.screenFactory = screenFactory
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = screenFactory.serviceLocator.make(factory: ActionLinkViewModel.init, parameters: .add, self)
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
