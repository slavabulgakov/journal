import UIKit

@MainActor
protocol NotesListScreenCoordinator: AnyObject {
    func show(_ note: Note)
    func addNewNote(to folder: EntityID<Folder>?, onFinish: @escaping (Note) -> Void)
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void)
    func showSettings(for folder: EntityID<Folder>?, onFinish: @escaping (Folder) -> Void)
}
