import CoreData
import SwiftUI

final class ActionLinksListItem: ObservableObject, ListItem {
    let entity: ActionLink
    let canDelete = true
    let canEdit = false
    var id: NSManagedObjectID { entity.objectID }
    var title: String { entity.name }

    init(entity: ActionLink) {
        self.entity = entity
    }
}
