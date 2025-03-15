import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let folder: Folder?
        let isCancelButtonShown = true
        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(_ viewContext: NSManagedObjectContext, folder: Folder?, coordinator: NoteViewCoordinator, externalContent: ExternalContent) {
            self.folder = folder
            self.context = viewContext
            self.coordinator = coordinator
            let template = folder?.template
            mode = CurrentValueSubject(.edit(.init(title: template?.title ?? "New note", data: template?.data, viewContext: viewContext, coordinator: coordinator, externalContent: externalContent)))
        }

        func edit() {}

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            let note = Note.insert(context: context, folder: folder)
            try note.change(title: viewModel.title, data: viewModel.output)
            try context.journal.saveIfNeeded()
            coordinator.dismissAndReturn(note)
        }

        func cancel() {
            coordinator.dismiss()
        }
    }
}
