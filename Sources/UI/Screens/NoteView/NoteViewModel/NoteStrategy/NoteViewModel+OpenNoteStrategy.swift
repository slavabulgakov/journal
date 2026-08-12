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
        private var note: Note
        private var cancellable: AnyCancellable?
        private let analytics: AnalyticsManagerProtocol

        init(
            note: EntityID<Note>,
            coordinator: NoteViewCoordinatorProtocol,
            entityListenersManager: EntityListenersManager,
            contextProvider: ContextProvider,
            analytics: AnalyticsManagerProtocol
        ) {
            viewContext = contextProvider.viewContext
            let note = note.object(from: viewContext)
            self.note = note
            self.coordinator = coordinator
            self.analytics = analytics
            mode = CurrentValueSubject(.view(.init(
                note: note,
                viewContext: viewContext,
                coordinator: coordinator
            )))
            cancellable = entityListenersManager.add(listener: self)
            analytics.track(JournalAnalyticsEvent.screenOpened(.note))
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
            analytics.track(JournalAnalyticsEvent.noteEditingStarted)
            mode.value = .edit(.init(data: note.data, viewContext: viewContext, coordinator: coordinator))
        }

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            let fields = try Note.Fields(from: viewModel.output)
            note.change(fields)
            try viewContext.journal.save()
            analytics.track(JournalAnalyticsEvent.noteSaved)
            switchToView()
        }

        func cancel() {
            analytics.track(JournalAnalyticsEvent.noteEditingCancelled)
            switchToView()
        }

        func addTextField(_ text: String) throws(JournalError) {
            guard case .view(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            viewModel.addTextField(text)
            try saveOrRollback(fields: viewModel.output)
            analytics.track(JournalAnalyticsEvent.noteFieldAdded)
        }

        private func saveOrRollback(fields: [Field]) throws(JournalError) {
            do {
                let fields = try Note.Fields(from: fields)
                note.change(fields)
                try viewContext.journal.save()
            } catch {
                viewContext.rollback()
                switchToView()
                throw error
            }
        }

        private func switchToView() {
            mode.value = .view(.init(
                note: note,
                viewContext: viewContext,
                coordinator: coordinator
            ))
        }
    }
}
