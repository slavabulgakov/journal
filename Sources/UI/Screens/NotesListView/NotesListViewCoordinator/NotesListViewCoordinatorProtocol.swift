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
        let presentationStyle = NoteViewCoordinator.PresentationStyle.add(folder: folder) { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
        }
        coordinator = NoteViewCoordinator(navigationController: navigationController, screenFactory: screenFactory, presentationStyle: presentationStyle)
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func dismiss() {
        log(log: "The method `dismiss` should be overridden.", type: .error)
    }
}
