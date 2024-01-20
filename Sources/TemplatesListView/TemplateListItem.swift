import CoreData

final class TemplateListItem: ListItem {
    @Published var title: String
    let entity: Template
    let id: NSManagedObjectID
    let canDelete = true
    let canEdit = true

    init(entity: Template) {
        self.entity = entity
        id = entity.objectID
        title = entity.title
    }
}
