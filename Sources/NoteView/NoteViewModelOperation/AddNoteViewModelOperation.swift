import Combine
import CoreData

final class AddNoteViewModelOperation: NoteViewModelOperation {
    var mode: CurrentValueSubject<NoteViewModel.Mode, Never>
    let title = ""
    let folder: Folder
    var data: Data? { folder.template?.data }
    private let context: NSManagedObjectContext
    private let coordinator: NoteViewCoordinator
    private let onAdded: (Note) -> Void

    init(context: NSManagedObjectContext, folder: Folder, coordinator: NoteViewCoordinator, onAdded: @escaping (Note) -> Void) {
        self.folder = folder
        self.context = context
        self.coordinator = coordinator
        self.onAdded = onAdded
        mode = CurrentValueSubject(.edit(NoteViewModel.EditNoteViewModel(title: folder.template?.title ?? "", data: folder.template?.data, context: context, coordinator: coordinator)))
    }

    func edit() {}

    func save() throws {
        guard case .edit(let viewModel) = mode.value else {
            throw JournalError.unexpected()
        }

        let note = Note.insert(context: context, folder: folder)
        note.change(title: viewModel.title, data: try viewModel.output)
        if context.hasChanges {
            try context.save()
        }
        
        coordinator.dismiss({ [weak self] in self?.onAdded(note) })
    }

    func cancel() {
        coordinator.dismiss({})
    }
}
