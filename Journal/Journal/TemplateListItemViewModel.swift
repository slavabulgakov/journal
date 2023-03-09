import CoreData

final class TemplateListItemViewModel: ObservableObject, ListItem {
    let title: String
    let entity: TemplateEntity
    let id: NSManagedObjectID

    init(entity: TemplateEntity) {
        self.entity = entity
        id = entity.objectID
        title = entity.title ?? ""
    }
}
