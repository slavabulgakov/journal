import UIKit

@MainActor
class BaseModalCoordinator<T>: NSObject, UIAdaptivePresentationControllerDelegate {
    let onFinish: ((T?) -> Void)
    var navigationController: UINavigationController

    init(_ navigationController: UINavigationController, onFinish: @escaping ((T?) -> Void) = { _ in log(log: "Completion closure should be assigned", type: .error) }) {
        self.navigationController = navigationController
        self.onFinish = onFinish
    }

    func start(vc: UIViewController) {
        let rootNavigationController = navigationController
        navigationController = UINavigationController(rootViewController: vc)
        navigationController.presentationController?.delegate = self
        rootNavigationController.present(navigationController, animated: true)
    }

    func dismissAndReturn(_ result: T) {
        navigationController.dismiss(animated: true) {
            self.onFinish(result)
        }
    }

    func dismiss() {
        navigationController.dismiss(animated: true) {
            self.onFinish(nil)
        }
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish(nil)
    }
}

@MainActor
class BaseModalCoordinator2<T>: NSObject, UIAdaptivePresentationControllerDelegate {
    let onFinish: ((T?) -> Void)
    var viewController: UIViewController

    init(_ viewController: UIViewController, onFinish: @escaping ((T?) -> Void) = { _ in log(log: "Completion closure should be assigned", type: .error) }) {
        self.viewController = viewController
        self.onFinish = onFinish
    }

    func start(vc: UIViewController) {
        let rootViewController = viewController
        viewController = vc
        vc.presentationController?.delegate = self
        rootViewController.present(vc, animated: true)
    }

    func dismissAndReturn(_ result: T) {
        viewController.dismiss(animated: true) {
            self.onFinish(result)
        }
    }

    func dismiss() {
        viewController.dismiss(animated: true) {
            self.onFinish(nil)
        }
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish(nil)
    }
}
