import CoreData

final class NoteListItem: ListItem {
    let title: String
    let id: NSManagedObjectID
    let entity: Note
    let canDelete = true
    let canEdit = false

    init(entity: Note) {
        self.entity = entity
        title = entity.title
        id = entity.objectID
    }
}
