import UIKit

final class NoteViewCoordinator: BaseModalCoordinator2<Note>, NoteViewCoordinatorProtocol {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    private let folder: Folder?

    init(navigationController: UINavigationController, serviceLocator: ServiceLocator, folder: Folder?, onFinish: @escaping (Note?) -> Void) {
        self.serviceLocator = serviceLocator
        self.folder = folder
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let strategy = serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, self)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        super.start(view: view, destination: { _ in })
    }
}
