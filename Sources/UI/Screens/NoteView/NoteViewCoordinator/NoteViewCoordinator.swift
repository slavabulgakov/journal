import UIKit

final class NoteViewCoordinator: EmptyRouteModalCoordinator<Note>, NoteViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    private let folder: EntityID<Folder>?

    init(viewController: UIViewController, serviceLocator: ServiceLocator, folder: EntityID<Folder>?, onFinish: @escaping (Note?) -> Void) {
        self.serviceLocator = serviceLocator
        self.folder = folder
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let strategy = serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, self)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        super.start(view: view)
    }
}
