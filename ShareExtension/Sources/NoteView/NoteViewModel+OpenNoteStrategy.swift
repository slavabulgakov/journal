import Combine
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener, ObservableObject {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let isCancelButtonShown = false
        var entity: Note? { note }
        private let viewContext: NSManagedObjectContext
        private var note: Note
        private var cancellable: AnyCancellable?

        init(_ coreData: CoreData, note: Note, coordinator: NoteViewCoordinator, externalContent: ExternalContent) {
            self.note = note
            viewContext = coreData.viewContext
            mode = CurrentValueSubject(.edit(.init(title: note.title, data: note.data, context: coreData.viewContext, coordinator: coordinator, externalContent: externalContent)))
            cancellable = coreData.add(listener: self)
        }

        func updated(_ entity: Note) {
            self.note = entity
            switch mode.value {
            case .edit(let viewModel):
                viewModel.title = note.title
                viewModel.input = note.data
            case .view:
                break
            }
        }

        func deleted() {
            NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
        }

        func edit() {}

        func save() throws  {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            note.change(title: viewModel.title, data: try viewModel.output, content: try viewModel.content)
            if viewContext.hasChanges {
                try viewContext.save()
            }
        }

        func cancel() {}
    }
}
