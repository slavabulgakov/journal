import Combine
import CoreData

final class AddNoteViewModelOperation: NoteViewModelOperation {
    var isEditMode = CurrentValueSubject<Bool, Never>(true)
    let title = ""
    let folder: Folder
    var data: Data? { folder.template?.data }
    var noteDidUpdate: (() -> Void)?
    private let context: NSManagedObjectContext
    private let coordinator: AddNoteViewCoordinator
    private let onAdded: (Note) -> Void

    init(context: NSManagedObjectContext, folder: Folder, coordinator: AddNoteViewCoordinator, onAdded: @escaping (Note) -> Void) {
        self.folder = folder
        self.context = context
        self.coordinator = coordinator
        self.onAdded = onAdded
    }

    func edit() {}

    func save() -> Note {
        let note = Note.insert(context: context, folder: folder)
        coordinator.dismiss({ [weak self] in self?.onAdded(note) })
        return note
    }

    func cancel() {
        coordinator.dismiss({})
    }

    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never> {
        coordinator.addActionLink()
    }

    func showFile(_ url: URL) -> Void {
    }
}
