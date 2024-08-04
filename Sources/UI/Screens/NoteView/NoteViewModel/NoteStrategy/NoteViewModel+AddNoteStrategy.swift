import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let folder: Folder?
        let isCancelButtonShown = true
        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(_ context: NSManagedObjectContext, folder: Folder?, coordinator: NoteViewCoordinator, externalContent: ExternalContent) {
            self.folder = folder
            self.context = context
            self.coordinator = coordinator
            let template = folder?.template
            mode = CurrentValueSubject(.edit(.init(title: template?.title ?? "New note", data: template?.data, context: context, coordinator: coordinator, externalContent: externalContent)))
        }

        func edit() {}

        func save() throws {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            let note = Note.insert(context: context, folder: folder)
            note.change(title: viewModel.title, data: try viewModel.output, content: try viewModel.content)
            if context.hasChanges {
                try context.save()
            }
            coordinator.dismissAndReturn(note)
        }

        func cancel() {
            coordinator.dismiss()
        }
    }
}
