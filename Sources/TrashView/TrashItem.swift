import CoreData

final class TrashItem: ListItem {
    let canDelete: Bool = true
    let canEdit: Bool = false
    var entity: Note
    var title: String = ""
    let id: NSManagedObjectID

    init(entity: Note) {
        self.entity = entity
        title = entity.title
        id = entity.objectID
    }
}
