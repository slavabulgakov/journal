import UIKit

@MainActor
protocol NotesListViewCoordinatorProtocol: AnyObject {
    func show(_ note: Note)
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void)
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void)
}
