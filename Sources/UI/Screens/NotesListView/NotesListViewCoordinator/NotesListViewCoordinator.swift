import UIKit

final class NotesListViewCoordinator: NSObject, NotesListViewCoordinatorProtocol, UIAdaptivePresentationControllerDelegate {
    var childCoordinators = [AnyObject]()
    var onFinish: (Note?) -> Void
    var navigationController: UINavigationController
    let screenFactory: ScreenFactory
    private var rootNavigationController: UINavigationController

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, onFinish: @escaping (Note?) -> Void) {
        self.onFinish = onFinish
        self.navigationController = navigationController
        rootNavigationController = navigationController
        self.screenFactory = screenFactory
    }

    func start() {
        let vc = screenFactory.makePickNotesView(coordinator: self)
        navigationController = UINavigationController(rootViewController: vc)
        navigationController.presentationController?.delegate = self
        rootNavigationController.present(navigationController, animated: true)
    }

    func show(_ note: Note) {
        log(log: "The method `show(_:)` is not supported by `NotesListViewCoordinator`", type: .error)
    }

    func dismissAndReturn(_ result: Note) {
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

extension RootCoordinator: NotesListViewCoordinatorProtocol {
    func show(_ note: Note) {
        let vc = screenFactory.makeEditNoteView(note, coordinator: self)
        navigationController.pushViewController(vc, animated: true)
    }
}
