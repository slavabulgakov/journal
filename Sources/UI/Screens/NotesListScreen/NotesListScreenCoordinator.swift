import UIKit

@MainActor
protocol NotesListScreenCoordinator: AnyObject {
    func show(_ note: Note)
    func addNewNote(to folder: EntityID<Folder>?, onFinish: @escaping (Note) -> Void)
    func showImportContentView(_ externalContent: any ExternalContent, in folder: EntityID<Folder>?)
    func showPremiumLimitWarning(maxNotesCount: Int, activeNotesCount: Int, onFinish: @escaping (Bool) -> Void)
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void)
    func showSettings(for folder: EntityID<Folder>?, onFinish: @escaping (Folder) -> Void)
}
