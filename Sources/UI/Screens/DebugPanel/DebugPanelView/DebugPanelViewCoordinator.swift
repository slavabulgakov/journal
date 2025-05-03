#if DEBUG
import UIKit

@MainActor
protocol DebugPanelViewCoordinatorProtocol: AnyObject {
    func showDebugDuplicationView()
    func showDebugPerfomanceView()
    func dismiss()
}

final class DebugPanelViewCoordinator: BaseModalCoordinator<Void>, DebugPanelViewCoordinatorProtocol {
    let screenFactory: ScreenFactory

    init(screenFactory: ScreenFactory, navigationController: UINavigationController, onFinish: @escaping (Void?) -> Void) {
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func showDebugDuplicationView() {
        let vc = screenFactory.makeDebugDuplicationView()
        navigationController.pushViewController(vc, animated: true)
    }

    func showDebugPerfomanceView() {
        navigationController.pushViewController(screenFactory.makePerfomanceView(), animated: true)
    }

    func start() {
        let vc = screenFactory.makeDebugPanel(coordinator: self)
        super.start(vc: vc)
    }
}

final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinatorProtocol {
    func showDebugDuplicationView() {}
    func showDebugPerfomanceView() {}
    func dismiss() {}
}

extension RootCoordinator {
    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { _ in
            self.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
#endif
