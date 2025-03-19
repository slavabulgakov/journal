import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let folder: Folder?
        let isCancelButtonShown = true
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(folder: Folder?, coordinator: NoteViewCoordinator, contextProvider: ContextProvider, externalContent: ExternalContent) {
            self.folder = folder
            viewContext = contextProvider.viewContext
            self.coordinator = coordinator
            let template = folder?.template
            mode = CurrentValueSubject(.edit(.init(title: template?.title ?? "New note", data: template?.data, viewContext: viewContext, coordinator: coordinator, externalContent: externalContent)))
        }

        func edit() {}

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            let note = Note.insert(context: viewContext, folder: folder)
            try note.change(title: viewModel.title, data: viewModel.output)
            try viewContext.journal.saveIfNeeded()
            coordinator.dismissAndReturn(note)
        }

        func cancel() {
            coordinator.dismiss()
        }
    }
}
