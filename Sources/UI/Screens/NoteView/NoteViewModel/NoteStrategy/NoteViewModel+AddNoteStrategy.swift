import Combine
import CoreData

extension NoteViewModel {
    final class AddNoteStrategy: NoteStrategy {
        let mode: CurrentValueSubject<NoteViewModel.Mode, Never>
        let folder: Folder?
        let isCancelButtonShown = true
        let isDeleteButtonShown = false
        var isMoveButtonShown = false
        let isTrashed = false
        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator
        private let analytics: AnalyticsManagerProtocol

        init(folder: EntityID<Folder>?, coordinator: NoteViewCoordinator, contextProvider: ContextProvider, analytics: AnalyticsManagerProtocol, mapSnapshotService: MapSnapshotService) {
            viewContext = contextProvider.viewContext
            let folder = folder?.object(from: viewContext)
            self.folder = folder
            self.coordinator = coordinator
            self.analytics = analytics
            let template = folder?.template
            mode = CurrentValueSubject(
                .edit(
                    .init(
                        data: template?.data,
                        viewContext: viewContext,
                        coordinator: coordinator,
                        mapSnapshotService: mapSnapshotService
                    )
                )
            )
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
            analytics.track(NoteTracking.Event.created)
            coordinator.dismissAndReturn(note)
        }

        func cancel() {
            analytics.track(NoteTracking.Event.creationCancelled)
            coordinator.dismiss()
        }

        func addTextField(_ text: String) throws(JournalError) {
            throw JournalError.unexpected()
        }

        func trackSeenEvent() {
            analytics.track(NoteTracking.Screen.addNote)
        }

        func delete() throws(JournalError) {}

        func recover() throws(JournalError) {}
        
        func move() {}
        
        func moveToTrash() throws(JournalError) {}
    }
}
