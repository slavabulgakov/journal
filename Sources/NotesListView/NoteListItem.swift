import CoreData

final class NoteListItem: ObservableObject, ListItem {
    let title: String
    let id: NSManagedObjectID
    let entity: NoteEntity
    let canDelete = true
    let canEdit = false

    init(entity: NoteEntity) {
        self.entity = entity
        title = entity.title ?? ""
        id = entity.objectID
    }
}
