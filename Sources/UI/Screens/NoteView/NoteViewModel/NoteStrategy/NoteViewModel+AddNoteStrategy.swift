import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let folder: Folder?
        let isCancelButtonShown = true
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(folder: EntityID<Folder>?, coordinator: NoteViewCoordinator, contextProvider: ContextProvider) {
            viewContext = contextProvider.viewContext
            let folder = folder?.object(from: viewContext)
            self.folder = folder
            self.coordinator = coordinator
            let template = folder?.template
            mode = CurrentValueSubject(.edit(.init(data: template?.data, viewContext: viewContext, coordinator: coordinator)))
        }

        func edit() {}

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            let fields = try Note.Fields(from: viewModel.output)
            let note = Note.insert(into: viewContext, folder: folder)
            do throws(JournalError) {
                note.change(fields)
                try viewContext.journal.saveOrRollback()
            } catch {
                throw error
            }
            coordinator.dismissAndReturn(note)
        }

        func cancel() {
            coordinator.dismiss()
        }

        func addTextField(_ text: String) throws(JournalError) {
            throw JournalError.unexpected()
        }
    }
}
