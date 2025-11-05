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

import SwiftUI

@MainActor
class BaseModalCoordinator2<T, Content: View>: NSObject, UIAdaptivePresentationControllerDelegate {
    let fooCoordinator = FooCoordinator<Content>()
    let onFinish: ((T?) -> Void)
    var viewController: UIViewController

    init(_ viewController: UIViewController, onFinish: @escaping ((T?) -> Void) = { _ in log(log: "Completion closure should be assigned", type: .error) }) {
        self.viewController = viewController
        self.onFinish = onFinish
    }

    func start(view: Content) {
        let rootViewController = viewController
        viewController = fooCoordinator.makeController(view: view)
        viewController.presentationController?.delegate = self
        rootViewController.present(viewController, animated: true)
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

@MainActor
class FooCoordinator<T: View>: ObservableObject {
    @Published var path = NavigationPath()

    @ViewBuilder
    func destination(for screen: Screen) -> some View {
    }

    func makeController(view: T) -> UIViewController {
        let rootView = RootView2(coordinator: self) {
            view
        }
        return UIHostingController(rootView: rootView)
    }

    struct RootView2: View {
        @ObservedObject var coordinator: FooCoordinator<T>
        var content: T

        init(coordinator: FooCoordinator<T>, @ViewBuilder content: () -> T) {
            self.coordinator = coordinator
            self.content = content()
        }

        var body: some View {
            NavigationStack(path: $coordinator.path) {
                content
                    .navigationDestination(for: Screen.self) { screen in
                        coordinator.destination(for: screen)
                    }
            }
        }
    }
}

enum Screen: Hashable {
    case foldersList
    case actionLinks
    case trash
    case importContentView
    case notesList(Folder)
}
