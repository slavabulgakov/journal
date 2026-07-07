import SwiftUI

@MainActor
protocol DebugPanelViewCoordinatorProtocol: AnyObject {
#if DEBUG
    func showDebugDuplicationView()
    func showDebugPerformanceView()
#endif
    func dismiss()
}

final class DebugPanelViewCoordinator: RouteBaseModalCoordinator<Void, DebugPanelViewRoute>, DebugPanelViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (Void?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    #if DEBUG
    func showDebugDuplicationView() {
        navigationState.push(.debugDuplicationView)
    }

    func showDebugPerformanceView() {
        navigationState.push(.debugPerformanceView)
    }
    #endif

    func start() {
        let viewModel = serviceLocator.make(factory: DebugPanelViewModel.init, parameters: self)
        let view = DebugPanelView(viewModel: viewModel)
        super.start(view: view, destination: destination)
    }

    @ViewBuilder
    private func destination(_ route: DebugPanelViewRoute) -> some View {
        switch route {
#if DEBUG
        case .debugPerformanceView:
            let viewModel = serviceLocator.make(factory: DebugPerformanceViewModel.init)
            DebugPerformanceView(viewModel: viewModel)
        case .debugDuplicationView:
            serviceLocator.make(factory: DebugDuplicationView.init)
#endif
        }
    }
}
