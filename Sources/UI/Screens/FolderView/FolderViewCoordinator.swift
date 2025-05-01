import UIKit

final class FolderViewCoordinator: NSObject, UIAdaptivePresentationControllerDelegate {
    var coordinator: NotesListViewCoordinator?
    var navigationController: UINavigationController
    private let rootNavigationController: UINavigationController
    let screenFactory: ScreenFactory
    let folder: Folder?
    let onFinish: (Folder?) -> Void

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, folder: Folder?, onFinish: @escaping (Folder?) -> Void) {
        self.navigationController = navigationController
        rootNavigationController = navigationController
        self.screenFactory = screenFactory
        self.folder = folder
        self.onFinish = onFinish
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        coordinator = NotesListViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.coordinator = nil
        })
        coordinator?.start()
    }

    func start() {
        let vc = screenFactory.makeFolderView(folder, coordinator: self, onEdited: onFinish)
        navigationController = UINavigationController(rootViewController: vc)
        navigationController.presentationController?.delegate = self
        rootNavigationController.present(navigationController, animated: true)
    }

    func dismissAndReturn(_ result: Folder) {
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
