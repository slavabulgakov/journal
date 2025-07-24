import UIKit

@MainActor
final class ShareRootViewCoordinator: NSObject, ShareRootViewCoordinatorProtocol, UIAdaptivePresentationControllerDelegate {
    let serviceLocator: ServiceLocator
    let navigationController: UINavigationController
    var coordinator: ShareContentContainerCoordinator?
    lazy var shareContentContainer: ShareContentContainer = ShareRootViewController(coordinator: self, serviceLocator: serviceLocator)
    private let onFinish: () -> Void

    init(navigationController: UINavigationController, onFinish: @escaping () -> Void, serviceLocator: ServiceLocator) {
        self.navigationController = navigationController
        self.onFinish = onFinish
        self.serviceLocator = serviceLocator
    }

    func start() {
        shareContentContainer.presentationController?.delegate = self
        navigationController.present(shareContentContainer, animated: true)
    }

    func dismiss() {
        navigationController.dismiss(animated: true, completion: { [weak self] in self?.onFinish() })
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish()
    }
}
