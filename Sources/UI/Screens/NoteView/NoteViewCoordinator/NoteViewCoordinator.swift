import UIKit

final class NoteViewCoordinator: BaseModalCoordinator2<Note>, NoteViewCoordinatorProtocol {
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()
    private let folder: Folder?

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, folder: Folder?, onFinish: @escaping (Note?) -> Void) {
        self.screenFactory = screenFactory
        self.folder = folder
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let strategy = screenFactory.serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, self)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        super.start(view: view, destination: { _ in })
    }
}
