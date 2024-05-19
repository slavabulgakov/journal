import CoreData

final class FolderListItem: ListItem {
    @Published var title: String
    let entity: Folder
    let id: NSManagedObjectID
    let canDelete = true
    let canEdit = true

    init(entity: Folder) {
        self.entity = entity
        id = entity.objectID
        title = entity.title
    }
}
