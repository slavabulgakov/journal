import UIKit

final class NoteViewCoordinator: NoteViewCoordinatorProtocol {
    var navigationController: UINavigationController
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    private let folder: Folder?
    private let onFinish: (Note?) -> Void
    private var rootNavigationController: UINavigationController

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, folder: Folder?, onFinish: @escaping (Note?) -> Void) {
        self.navigationController = navigationController
        rootNavigationController = navigationController
        self.screenFactory = screenFactory
        self.folder = folder
        self.onFinish = onFinish
    }

    func start() {
        let vc = screenFactory.makeAddNoteView(folder, coordinator: self)
        navigationController = UINavigationController(rootViewController: vc)
        rootNavigationController.present(navigationController, animated: true)
    }
    
    func dismissAndReturn(_ result: Note) {
        navigationController.dismiss(animated: true) {
            self.onFinish(result)
        }
    }

    func dismiss() {
        navigationController.dismiss(animated: true, completion: {
            self.onFinish(nil)
        })
    }
}
