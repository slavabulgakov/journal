import UIKit

@MainActor
protocol ImportContentContainerCoordinator: AnyObject {
    var screenFactory: ScreenFactory { get }
    var navigationController: UINavigationController { get }
    var childCoordinators: [AnyObject] { get set }
    func start()
    #if DEBUG
    func showDebugPanel()
    #endif
}

#if DEBUG
extension ImportContentContainerCoordinator {
    func showDebugPanel() {
//        var coordinator: DebugPanelViewCoordinator!
//        coordinator = DebugPanelViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] _ in
//            self?.childCoordinators.removeAll(where: { $0 === coordinator })
//            coordinator = nil
//        })
//        childCoordinators.append(coordinator)
//        coordinator.start()
    }
}
#endif
