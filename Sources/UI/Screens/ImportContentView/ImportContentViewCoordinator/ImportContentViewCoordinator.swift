import UIKit
import Combine

@MainActor
final class ImportContentViewCoordinator: NSObject, ImportContentViewCoordinatorProtocol, UIAdaptivePresentationControllerDelegate {
    let serviceLocator: ServiceLocator
    let viewController: UIViewController
    var coordinator: ImportContentContainerCoordinator?
    lazy var container: ImportContentContainer = ImportContentViewController(coordinator: self)
    private let onFinish: () -> Void

    init(viewController: UIViewController, onFinish: @escaping () -> Void, serviceLocator: ServiceLocator) {
        self.viewController = viewController
        self.serviceLocator = serviceLocator
        self.onFinish = onFinish
    }

    func start() {
        container.presentationController?.delegate = self
        container.isModalInPresentation = true
        viewController.present(container, animated: true)
    }

    func dismiss() {
        viewController.dismiss(animated: true, completion: { [weak self] in self?.onFinish() })
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish()
    }
}
