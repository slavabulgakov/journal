import CoreData

final class TemplateListItem: ListItem {
    @Published var title: String
    let entity: TemplateEntity
    let id: NSManagedObjectID
    let canDelete = true
    let canEdit = true

    init(entity: TemplateEntity) {
        self.entity = entity
        id = entity.objectID
        title = entity.title
    }
}
