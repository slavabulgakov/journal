import CoreData

final class TrashItem: Identifiable {
    var entity: Note
    var title: String = ""
    var templateName: String { entity.template.title }
    let id: NSManagedObjectID

    init(entity: Note) {
        self.entity = entity
        title = entity.title
        id = entity.objectID
    }
}
