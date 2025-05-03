import UIKit

final class NotesListViewCoordinator: BaseModalCoordinator<Note>, NotesListViewCoordinatorProtocol {
    var childCoordinators = [AnyObject]()
    let screenFactory: ScreenFactory

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, onFinish: @escaping (Note?) -> Void) {
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makePickNotesView(coordinator: self)
        super.start(vc: vc)
    }

    func show(_ note: Note) {
        log(log: "The method `show(_:)` is not supported by `NotesListViewCoordinator`", type: .error)
    }
}

extension RootCoordinator: NotesListViewCoordinatorProtocol {
    func show(_ note: Note) {
        let vc = screenFactory.makeEditNoteView(note, coordinator: self)
        navigationController.pushViewController(vc)
    }
}
