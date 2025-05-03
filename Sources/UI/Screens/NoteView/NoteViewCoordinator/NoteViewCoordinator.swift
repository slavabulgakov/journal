import UIKit

final class NoteViewCoordinator: BaseModalCoordinator<Note>, NoteViewCoordinatorProtocol {
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    private let folder: Folder?

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, folder: Folder?, onFinish: @escaping (Note?) -> Void) {
        self.screenFactory = screenFactory
        self.folder = folder
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeAddNoteView(folder, coordinator: self)
        super.start(vc: vc)
    }
}
