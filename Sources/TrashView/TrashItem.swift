import CoreData

final class TrashItem: Identifiable {
    var entity: Note
    var title: String = ""
    let id: NSManagedObjectID

    init(entity: Note) {
        self.entity = entity
        title = entity.title
        id = entity.objectID
    }
}
