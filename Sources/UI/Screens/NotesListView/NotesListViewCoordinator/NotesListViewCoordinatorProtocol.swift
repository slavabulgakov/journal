import UIKit

@MainActor
protocol NotesListViewCoordinatorProtocol: AnyObject {
    var childCoordinators: [AnyObject] { get set }
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    func show(_ note: Note)
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void)
    func dismiss()
}

extension NotesListViewCoordinatorProtocol {
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        var coordinator: NoteViewCoordinator!
        coordinator = NoteViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, folder: folder, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func dismiss() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }
}
