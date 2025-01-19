import Combine
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let isCancelButtonShown = false
        var entity: Note?
        private let viewContext: NSManagedObjectContext
        private var cancellable: AnyCancellable?

        init(_ coreData: CoreData, note: Note, coordinator: NoteViewCoordinator, externalContent: ExternalContent) {
            entity = note
            viewContext = coreData.viewContext
            mode = CurrentValueSubject(.edit(.init(title: note.title, data: note.data, context: coreData.viewContext, coordinator: coordinator, externalContent: externalContent)))
            cancellable = coreData.add(listener: self)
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

        func save() throws  {
            guard case .edit(let viewModel) = mode.value, let entity else {
                throw JournalError.unexpected()
            }
            let tokens = try viewModel.words.map({ Token.findOrCreate(word: $0, context: viewContext) })
            entity.change(title: viewModel.title, data: try viewModel.output, content: try viewModel.content, tokens: tokens)
            if viewContext.hasChanges {
                try viewContext.save()
            }
        }

        func cancel() {}
    }
}
