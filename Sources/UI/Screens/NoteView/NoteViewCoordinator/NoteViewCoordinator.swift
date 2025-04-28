import UIKit

final class NoteViewCoordinator: NoteViewCoordinatorProtocol {
    enum PresentationStyle {
        case show(Note)
        case add(folder: Folder?, onFinish: (Note?) -> Void)
    }

    var navigationController: UINavigationController
    private var rootNavigationController: UINavigationController
    let screenFactory: ScreenFactory
    private let presentationStyle: PresentationStyle
    var childCoordinators = [AnyObject]()

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, presentationStyle: PresentationStyle) {
        self.navigationController = navigationController
        rootNavigationController = navigationController
        self.screenFactory = screenFactory
        self.presentationStyle = presentationStyle
    }

    func start() {
        switch presentationStyle {
        case .show(let note):
            let vc = screenFactory.makeEditNoteView(note, coordinator: self)
            navigationController.pushViewController(vc, animated: true)
        case .add(let folder, _):
            let vc = screenFactory.makeAddNoteView(folder, coordinator: self)
            navigationController = UINavigationController(rootViewController: vc)
            rootNavigationController.present(navigationController, animated: true)
        }
    }
    
    func dismissAndReturn(_ result: Note) {
        guard case .add(_, let onFinish) = presentationStyle else {
            log(.unexpected())
            return 
        }
        navigationController.dismiss(animated: true) {
            onFinish(result)
        }
    }

    func dismiss() {
        guard case .add(_, let onFinish) = presentationStyle else {
            log(.unexpected())
            return 
        }
        navigationController.dismiss(animated: true, completion: {
            onFinish(nil)
        })
    }
}
