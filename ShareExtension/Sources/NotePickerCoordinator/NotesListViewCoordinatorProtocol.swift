import UIKit

@MainActor
protocol NotesListViewCoordinatorProtocol: AnyObject {
    var childCoordinators: [AnyObject] { get set }
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    func show(_ note: Note)
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void)
    func dismiss()
    func back()
}

extension NotesListViewCoordinatorProtocol {
    func back() {
        log(log: "The method `back` should be overridden.", type: .error)
    }

    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {}

    func dismiss() {}
}
