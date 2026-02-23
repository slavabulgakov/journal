import SwiftUI

@MainActor
protocol DebugPanelViewCoordinatorProtocol: AnyObject {
#if DEBUG
    func showDebugDuplicationView()
    func showDebugPerformanceView()
#endif
    func dismiss()
}

final class DebugPanelViewCoordinator: BaseModalCoordinator<Void>, DebugPanelViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator

    init(serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping (Void?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    #if DEBUG
    func showDebugDuplicationView() {
        router.push(.debugDuplicationView)
    }

    func showDebugPerformanceView() {
        router.push(.debugPerformanceView)
    }
    #endif

    func start() {
        let viewModel = serviceLocator.make(factory: DebugPanelViewModel.init, parameters: self)
        let view = DebugPanelView(viewModel: viewModel)
        super.start(view: view, destination: destination)
    }

    @ViewBuilder
    private func destination(_ screen: Screen) -> some View {
        switch screen {
#if DEBUG
        case .debugPerformanceView:
            let viewModel = serviceLocator.make(factory: DebugPerformanceViewModel.init)
            DebugPerformanceView(viewModel: viewModel)
        case .debugDuplicationView:
            serviceLocator.make(factory: DebugDuplicationView.init)
#endif
        default:
            UnexpectedScreen(screen)
        }
    }
}

#if DEBUG
// DebugPanelViewCoordinatorMock is used in DebugPanelView #Preview. `periphery:ignore` was added because Periphery complains "Unused class 'DebugPanelViewCoordinatorMock'"
// periphery:ignore
final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinatorProtocol {
    func showDebugDuplicationView() {}
    func showDebugPerformanceView() {}
    func dismiss() {}
}
#endif
