import CoreData
import SwiftUI

class CustomFieldsListItem: ObservableObject, ListItem {
    let entity: Field
    let canDelete = true
    let canEdit = false
    var id: NSManagedObjectID { entity.objectID }
    var title: String { entity.name }

    init(entity: Field) {
        self.entity = entity
    }
}
