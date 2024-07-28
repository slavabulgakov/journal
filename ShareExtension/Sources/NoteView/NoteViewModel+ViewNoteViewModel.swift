import CoreData

extension NoteViewModel {
    final class ViewNoteViewModel: BaseViewModel {
        var title: String
        init(title: String, data: Data, context: NSManagedObjectContext, coordinator: NoteViewCoordinator) {
            self.title = title
        }
    }
}
