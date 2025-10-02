import UIKit

@MainActor
protocol NotesListViewCoordinatorProtocol: AnyObject {
    var childCoordinators: [AnyObject] { get set }
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    func show(_ note: Note)
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void)
    func dismiss()
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void)
}

extension NotesListViewCoordinatorProtocol {
    func dismiss() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }
}
