import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let folder: Folder?
        let isCancelButtonShown = true
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(folder: Folder?, coordinator: NoteViewCoordinator, contextProvider: ContextProvider) {
            self.folder = folder
            viewContext = contextProvider.viewContext
            self.coordinator = coordinator
            let template = folder?.template
            mode = CurrentValueSubject(.edit(.init(data: template?.data, viewContext: viewContext, coordinator: coordinator)))
        }

        func edit() {}

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            let note = Note.insert(into: viewContext)
            note.folder = folder
            do {
                try note.change(data: viewModel.output)
                try viewContext.journal.saveOrRollback()
            } catch {
                throw error
            }
            coordinator.dismissAndReturn(note)
        }

        func cancel() {
            coordinator.dismiss()
        }
    }
}
