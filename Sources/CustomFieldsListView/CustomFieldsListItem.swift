import CoreData

struct CustomFieldsListItem: ListItem {
    var id: NSManagedObjectID { entity.objectID }
    let entity: CustomFieldEntity
    var title: String { entity.name ?? "" }
}
