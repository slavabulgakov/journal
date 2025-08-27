import UIKit

@MainActor
final class ImportContentViewCoordinator: NSObject, ImportContentViewCoordinatorProtocol, UIAdaptivePresentationControllerDelegate {
    let serviceLocator: ServiceLocator
    let navigationController: UINavigationController
    var coordinator: ImportContentContainerCoordinator?
    lazy var сontainer: ImportContentContainer = ImportContentViewController(coordinator: self)
    private let onFinish: () -> Void

    init(navigationController: UINavigationController, onFinish: @escaping () -> Void, serviceLocator: ServiceLocator) {
        self.navigationController = navigationController
        self.onFinish = onFinish
        self.serviceLocator = serviceLocator
    }

    func start() {
        сontainer.presentationController?.delegate = self
        navigationController.present(сontainer, animated: true)
    }

    func dismiss() {
        navigationController.dismiss(animated: true, completion: { [weak self] in self?.onFinish() })
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish()
    }
}
