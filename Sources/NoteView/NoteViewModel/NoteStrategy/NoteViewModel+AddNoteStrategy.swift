import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let title = ""
        let folder: Folder?
        var data: Data? { folder?.template?.data }
        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator
        private let onAdded: (Note) -> Void

        init(_ context: NSManagedObjectContext, folder: Folder?, coordinator: NoteViewCoordinator, onAdded: @escaping (Note) -> Void) {
            self.folder = folder
            self.context = context
            self.coordinator = coordinator
            self.onAdded = onAdded
            let template = folder?.template
            mode = CurrentValueSubject(.edit(.init(title: template?.title ?? "", data: template?.data, context: context, coordinator: coordinator)))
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
}
