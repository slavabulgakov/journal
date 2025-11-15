import UIKit
import Combine

@MainActor
final class ImportContentViewCoordinator: NSObject, ImportContentViewCoordinatorProtocol, UIAdaptivePresentationControllerDelegate {
    let serviceLocator: ServiceLocator
    let viewController: UIViewController
    var coordinator: ImportContentContainerCoordinator?
    lazy var сontainer: ImportContentContainer = ImportContentViewController(coordinator: self)
    private let onFinish: PassthroughSubject<Void, Never>?

    init(viewController: UIViewController, serviceLocator: ServiceLocator) {
        self.viewController = viewController
        self.serviceLocator = serviceLocator
        onFinish = serviceLocator.getIfAvailable(PassthroughSubject<Void, Never>.self) ?? PassthroughSubject()
    }

    func start() {
        сontainer.presentationController?.delegate = self
        viewController.present(сontainer, animated: true)
    }

    func dismiss() {
        viewController.dismiss(animated: true, completion: { [weak self] in self?.onFinish?.send() })
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish?.send()
    }
}
