#if DEBUG
import SwiftUI

@MainActor
protocol DebugPanelViewCoordinatorProtocol: AnyObject {
    func showDebugDuplicationView()
    func showDebugPerfomanceView()
    func dismiss()
}

final class DebugPanelViewCoordinator: BaseModalCoordinator<Void>, DebugPanelViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (Void?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func showDebugDuplicationView() {
        navigator.push(.debugDuplicationView)
    }

    func showDebugPerfomanceView() {
        navigator.push(.debugPerfomanceView)
    }

    func start() {
        let viewModel = serviceLocator.make(factory: DebugPanelViewModel.init, parameters: self)
        let view = DebugPanelView(viewModel: viewModel)
        super.start(view: view, destination: destination)
    }

    @ViewBuilder
    private func destination(_ screen: Screen) -> some View {
        switch screen {
        case .debugPerfomanceView:
            let viewModel = serviceLocator.make(factory: DebugPerfomanceViewModel.init)
            DebugPerfomanceView(viewModel: viewModel)
        case .debugDuplicationView:
            serviceLocator.make(factory: DebugDuplicationView.init)
        default:
            UnexpectedScreen(screen)
        }
    }
}

final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinatorProtocol {
    func showDebugDuplicationView() {}
    func showDebugPerfomanceView() {}
    func dismiss() {}
}
#endif
