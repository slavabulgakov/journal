import UIKit

@MainActor
protocol NotesListViewCoordinatorProtocol: AnyObject {
    func show(_ note: Note)
    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void)
    func dismiss()
    func back()
}

extension NotesListViewCoordinatorProtocol {
    func back() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }

    func addNewNote(to folder: Folder?, onFinish: @escaping (Note) -> Void) {
        log(log: "The method `\(#function)` is not supported.", type: .error)
    }

    func dismiss() {
        log(log: "The method `\(#function)` is not supported.", type: .error)
    }
}
