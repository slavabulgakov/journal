import CoreData

struct CustomFieldsListItem: ListItem {
    let entity: CustomFieldEntity
    let canDelete = true
    let canEdit = false
    var id: NSManagedObjectID { entity.objectID }
    var title: String { entity.name ?? "" }
}
