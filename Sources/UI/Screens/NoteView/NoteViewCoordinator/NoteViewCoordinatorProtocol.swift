import UIKit

@MainActor
protocol NoteViewCoordinatorProtocol: AnyObject {
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    var childCoordinators: [AnyObject] { get set }

    func addActionLink(onFinish: @escaping (ActionLink) -> Void)
    func showFile(_ url: URL)
    func showDataExtractor(actionLink: ActionLink, data: Data, onFill: @escaping ([String: String]) -> Void)
}

extension NoteViewCoordinatorProtocol {
    func addActionLink(onFinish: @escaping (ActionLink) -> Void) {
        var coordinator: ActionLinkViewCoordinator!
        coordinator = ActionLinkViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] actionLink in
            if let actionLink {
                onFinish(actionLink)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFile(_ url: URL) {
        navigationController.presentViewController(screenFactory.makeQuickLookPreviewController(url: url), withNavigationController: false)
    }

    func showDataExtractor(actionLink: ActionLink, data: Data, onFill: @escaping ([String: String]) -> Void) {
        var coordinator: ImportDataCoordinator!
        coordinator = ImportDataCoordinator(navigationController: navigationController, screenFactory: screenFactory, actionLink: actionLink, data: data, onFinish: { [weak self] result in
            if let result {
                onFill(result)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: NoteViewCoordinatorProtocol {}
