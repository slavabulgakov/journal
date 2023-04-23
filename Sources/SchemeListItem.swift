import CoreData

final class SchemeListItem: ListItem, Hashable {
    let title: String
    let id: NSManagedObjectID
    let entity: SchemeEntity
    let canDelete = true
    let canEdit: Bool

    init(entity: SchemeEntity, canEdit: Bool) {
        self.entity = entity
        self.canEdit = canEdit
        title = entity.name ?? ""
        id = entity.objectID
    }

    convenience init(entity: SchemeEntity) {
        self.init(entity: entity, canEdit: true)
    }

    static func == (lhs: SchemeListItem, rhs: SchemeListItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
