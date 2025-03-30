import Combine
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let isCancelButtonShown = false
        var entity: Note?
        private let viewContext: NSManagedObjectContext
        private var cancellable: AnyCancellable?

        init(
            note: Note,
            coordinator: NoteViewCoordinator,
            entityListenersManager: EntityListenersManager,
            contextProvider: ContextProvider,
            externalContent: ExternalContent
        ) {
            entity = note
            viewContext = contextProvider.viewContext
            mode = CurrentValueSubject(.edit(.init(title: note.title, data: note.data, viewContext: viewContext, coordinator: coordinator, externalContent: externalContent)))
            cancellable = entityListenersManager.add(listener: self)
        }

        func updated(_ entity: Note) {
            self.entity = entity
            switch mode.value {
            case .edit(let viewModel):
                viewModel.title = entity.title
                viewModel.input = entity.data
            }
        }

        func deleted() {
            NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
        }

        func edit() {}

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value, let entity else {
                throw JournalError.unexpected()
            }
            try entity.change(title: viewModel.title, data: viewModel.output)
            try viewContext.journal.saveIfNeeded()
        }

        func cancel() {}
    }
}
