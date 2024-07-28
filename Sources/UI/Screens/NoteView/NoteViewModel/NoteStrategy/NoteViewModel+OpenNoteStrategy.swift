import Combine
import Foundation
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener, ObservableObject {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        var isCancelButtonShown: Bool { mode.value.isEditMode }
        var entity: Note? { note }
        private let coordinator: NoteViewCoordinator
        private let coreData: CoreData
        private let shareContent: ShareContent?
        private var note: Note
        private var cancellable: AnyCancellable?
        private var context: NSManagedObjectContext { coreData.viewContext }

        init(_ coreData: CoreData, note: Note, coordinator: NoteViewCoordinator, shareContent: ShareContent?) {
            self.note = note
            self.coordinator = coordinator
            self.coreData = coreData
            self.shareContent = shareContent
            mode = CurrentValueSubject(.view(.init(title: note.title, data: note.data, context: coreData.viewContext, coordinator: coordinator)))
            cancellable = coreData.add(listener: self)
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
            mode.value = .edit(.init(title: note.title, data: note.data, context: context, coordinator: coordinator, shareContent: shareContent))
        }

        func save() throws  {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }

            note.change(title: viewModel.title, data: try viewModel.output, content: try viewModel.content)
            if context.hasChanges {
                try context.save()
            }

            mode.value = .view(.init(title: note.title, data: note.data, context: context, coordinator: coordinator))
        }

        func cancel() {
            if context.hasChanges {
                context.rollback()
            }

            mode.value = .view(.init(title: note.title, data: note.data, context: context, coordinator: coordinator))
        }
    }
}
