import UIKit

@MainActor
protocol NoteViewCoordinatorProtocol: AnyObject {
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    var childCoordinators: [AnyObject] { get set }

    func addActionLink(onFinish: @escaping (ActionLink) -> Void)
    func showFile(_ url: URL)
}

extension NoteViewCoordinatorProtocol {
    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        var coordinator: ActionLinkViewCoordinator!
        coordinator = ActionLinkViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] actionLink in
            if let actionLink {
                onFinish(actionLink)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFile(_ url: URL) {
        navigationController.presentViewController(screenFactory.makeQuickLookPreviewController(url: url), withNavigationController: false)
    }
}
