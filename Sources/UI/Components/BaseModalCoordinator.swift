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
        navigationController.navigationBar.prefersLargeTitles = true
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
