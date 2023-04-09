import CoreData

final class SchemeListItem: ListItem, Hashable {
    let title: String
    let id: NSManagedObjectID
    let entity: SchemeEntity
    let canDelete = true
    let canEdit = true

    init(entity: SchemeEntity) {
        self.entity = entity
        title = entity.name ?? ""
        id = entity.objectID
    }

    static func == (lhs: SchemeListItem, rhs: SchemeListItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
