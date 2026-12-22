import Combine
import Foundation
import CoreData

extension NoteViewModel {
    final class OpenNoteStrategy: NoteStrategy, EntityListener {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        var isCancelButtonShown: Bool { mode.value.isEditMode }
        var isMoveButtonShown: Bool { note.movedToTrash == nil }
        var isDeleteButtonShown = true
        var isTrashed: Bool { note.movedToTrash != nil }
        var entity: Note? { note }
        private let coordinator: NoteViewCoordinatorProtocol
        private let viewContext: NSManagedObjectContext
        private var note: Note
        private var cancellable: AnyCancellable?
        private let analytics: AnalyticsManagerProtocol
        private let contextProvider: ContextProvider
        private let mapSnapshotService: MapSnapshotService
        private var shouldIgnoreNextDeleteNotification = false

        init(
            note: EntityID<Note>,
            coordinator: NoteViewCoordinatorProtocol,
            entityListenersManager: EntityListenersManager,
            contextProvider: ContextProvider,
            analytics: AnalyticsManagerProtocol,
            mapSnapshotService: MapSnapshotService
        ) {
            self.contextProvider = contextProvider
            viewContext = contextProvider.viewContext
            let note = note.object(from: viewContext)
            self.note = note
            self.coordinator = coordinator
            self.analytics = analytics
            self.mapSnapshotService = mapSnapshotService
            mode = CurrentValueSubject(.view(.init(
                note: note,
                viewContext: viewContext,
                mapSnapshotService: mapSnapshotService,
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
            guard !shouldIgnoreNextDeleteNotification else {
                shouldIgnoreNextDeleteNotification = false
                return
            }
            NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
        }

        func edit() {
            analytics.track(NoteTracking.Event.editingStarted)
            mode.value = .edit(
                .init(
                    data: note.data,
                    viewContext: viewContext,
                    coordinator: coordinator,
                    mapSnapshotService: mapSnapshotService
                )
            )
        }

        func save() throws(JournalError) {
            guard case .edit(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            let fields = try Note.Fields(from: viewModel.output)
            note.change(fields)
            try viewContext.journal.save()
            analytics.track(NoteTracking.Event.saved)
            switchToView()
        }

        func cancel() {
            analytics.track(NoteTracking.Event.editingCancelled)
            switchToView()
        }

        func addTextField(_ text: String) throws(JournalError) {
            guard case .view(let viewModel) = mode.value else {
                throw JournalError.unexpected()
            }
            viewModel.addTextField(text)
            try saveOrRollback(fields: viewModel.output)
            analytics.track(NoteTracking.Event.fieldAdded)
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
                mapSnapshotService: mapSnapshotService,
                coordinator: coordinator
            ))
        }

        func trackSeenEvent() {
            analytics.track(NoteTracking.Screen.note)
        }

        func delete() throws(JournalError) {
            TrashedNotesCleaner.deleteAttachments(of: note, contextProvider: contextProvider)
            note.delete(in: viewContext)
            analytics.track(TrashTracking.Event.notePermanentlyDeleted)
            try viewContext.journal.save()
            shouldIgnoreNextDeleteNotification = true
        }

        func moveToTrash() throws(JournalError) {
            note.markAsMovedToTrash()
            analytics.track(NoteTracking.Event.movedToTrash)
            try viewContext.journal.save()
        }

        func recover() throws(JournalError) {
            note.recoverUserDeletion()
            try viewContext.journal.save()
            analytics.track(TrashTracking.Event.noteRecovered)
        }

        func move() {
            coordinator.showFolderPicker { [weak self] pickedFolder in
                guard let self else { return }

                let folder: Folder? = switch pickedFolder {
                case .folder(let folder):
                    folder
                case .notesFolder:
                    nil
                }

                note.changeFolder(to: folder)
                analytics.track(NoteTracking.Event.moved)

                do throws(JournalError) {
                    try viewContext.journal.saveOrRollback()
                } catch {
                    log(error)
                }
            }
        }
    }
}
