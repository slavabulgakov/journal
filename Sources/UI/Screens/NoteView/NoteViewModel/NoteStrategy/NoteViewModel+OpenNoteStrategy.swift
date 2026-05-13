import Combine
import Foundation
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        var isCancelButtonShown: Bool { mode.value.isEditMode }
        var entity: Note? { note }
        private let coordinator: NoteViewCoordinatorProtocol
        private let viewContext: NSManagedObjectContext
        private let phoneNumbersManager: PhoneNumbersManager
        private var note: Note
        private var cancellable: AnyCancellable?

        init(
            note: EntityID<Note>,
            coordinator: NoteViewCoordinatorProtocol,
            entityListenersManager: EntityListenersManager,
            contextProvider: ContextProvider,
            phoneNumbersManager: PhoneNumbersManager
        ) {
            viewContext = contextProvider.viewContext
            self.phoneNumbersManager = phoneNumbersManager
            let note = note.object(from: viewContext)
            self.note = note
            self.coordinator = coordinator
            mode = CurrentValueSubject(.view(.init(
                data: note.data,
                created: note.created,
                edited: note.edited,
                viewContext: viewContext,
                coordinator: coordinator
            )))
            cancellable = entityListenersManager.add(listener: self)
        }

        func updated(_ entity: Note) {
            self.note = entity
            switch mode.value {
            case .edit(let viewModel):
                viewModel.input = note.data
            case .view(let viewModel):
                viewModel.input = note.data
            }
        }

        func deleted() {
            NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
        }

        func edit() {
            mode.value = .edit(.init(data: note.data, viewContext: viewContext, coordinator: coordinator))
        }

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            let oldFields = try note.fields
            try note.change(data: viewModel.output)
            try viewContext.journal.save()
            phoneNumbersManager.updatePhoneNumbers(from: note, oldFields: oldFields)
            switchToView()
        }

        func cancel() {
            switchToView()
        }

        func addTextField(_ text: String) throws(JournalError) {
            guard case .view(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            viewModel.addTextField(text)
            try saveOrRollback(data: viewModel.output)
        }

        private func saveOrRollback(data: Data) throws(JournalError) {
            do {
                try note.change(data: data)
                try viewContext.journal.save()
            } catch {
                viewContext.rollback()
                switchToView()
                throw error
            }
        }

        private func switchToView() {
            mode.value = .view(.init(
                data: note.data,
                created: note.created,
                edited: note.edited,
                viewContext: viewContext,
                coordinator: coordinator
            ))
        }
    }
}
