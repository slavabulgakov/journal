import CoreData

extension TrashViewModel {
    final class TrashItem: Identifiable {
        let entity: Note
        let title: String
        var templateName: String { entity.folder?.title ?? "Folder was removed" }
        let id: NSManagedObjectID

        init(entity: Note) {
            self.entity = entity
            title = entity.title
            id = entity.objectID
        }
    }
}
