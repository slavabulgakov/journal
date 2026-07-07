import SwiftUI

@MainActor
class BaseModalCoordinator<T>: NSObject, UIAdaptivePresentationControllerDelegate {
    let navigationState = NavigationState<Screen>()
    let onFinish: ((T?) -> Void)
    var viewController: UIViewController

    init(_ viewController: UIViewController, onFinish: @escaping ((T?) -> Void) = { _ in log(log: "Completion closure should be assigned", type: .error) }) {
        self.viewController = viewController
        self.onFinish = onFinish
    }

    func start(view: some View, @ViewBuilder destination: @escaping (Screen) -> some View) {
        let rootViewController = viewController
        viewController = navigationState.makeViewController(content: view, destination: destination)
        viewController.presentationController?.delegate = self
        rootViewController.present(viewController, animated: true)
    }

    func start(view: some View) {
        start(view: view, destination: { _ in })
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
