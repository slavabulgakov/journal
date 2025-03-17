import Combine
import Foundation
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        var isCancelButtonShown: Bool { mode.value.isEditMode }
        var entity: Note? { note }
        private let coordinator: NoteViewCoordinator
        private let externalContent: ExternalContent
        private let viewContext: NSManagedObjectContext
        private var note: Note
        private var cancellable: AnyCancellable?

        init(
            note: Note,
            coordinator: NoteViewCoordinator,
            entityListenersManager: EntityListenersManager,
            contextProvider: ContextProvider,
            externalContent: ExternalContent
        ) {
            self.note = note
            self.coordinator = coordinator
            self.externalContent = externalContent
            viewContext = contextProvider.viewContext
            mode = CurrentValueSubject(.view(.init(title: note.title, data: note.data, viewContext: contextProvider.viewContext, coordinator: coordinator)))
            cancellable = entityListenersManager.add(listener: self)
        }

        func updated(_ entity: Note) {
            self.note = entity
            switch mode.value {
            case .edit(let viewModel):
                viewModel.title = note.title
                viewModel.input = note.data
            case .view(let viewModel):
                viewModel.title = note.title
                viewModel.input = note.data
            }
        }

        func deleted() {
            NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
        }

        func edit() {
            mode.value = .edit(.init(title: note.title, data: note.data, viewContext: viewContext, coordinator: coordinator, externalContent: externalContent))
        }

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            try note.change(title: viewModel.title, data: viewModel.output)
            try viewContext.journal.saveIfNeeded()

            mode.value = .view(.init(title: note.title, data: note.data, viewContext: viewContext, coordinator: coordinator))
        }

        func cancel() {
            if viewContext.hasChanges {
                viewContext.rollback()
            }

            mode.value = .view(.init(title: note.title, data: note.data, viewContext: viewContext, coordinator: coordinator))
        }
    }
}
