import UIKit

@MainActor
final class ImportContentViewCoordinator: NSObject, ImportContentViewCoordinatorProtocol, UIAdaptivePresentationControllerDelegate {
    let serviceLocator: ServiceLocator
    let viewController: UIViewController
    var coordinator: ImportContentContainerCoordinator?
    lazy var сontainer: ImportContentContainer = ImportContentViewController(coordinator: self)
    private let onFinish: () -> Void

    init(viewController: UIViewController, onFinish: @escaping () -> Void, serviceLocator: ServiceLocator) {
        self.viewController = viewController
        self.onFinish = onFinish
        self.serviceLocator = serviceLocator
    }

    func start() {
        сontainer.presentationController?.delegate = self
        viewController.present(сontainer, animated: true)
    }

    func dismiss() {
        viewController.dismiss(animated: true, completion: { [weak self] in self?.onFinish() })
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish()
    }
}
