import SwiftUI
import CoreData

final class CustomFieldsListViewModel: ListViewModel {
    @Published var items = [CustomFieldsListItem]()
    var isAddButtonVisible: Bool { true }
    var show: (CustomFieldEntity?) -> Void
    var title: String = "CustomFieldsListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldEntity?) -> Void) {
        self.context = context
        self.show = show
    }

    func add() {
        show(nil)
    }

    func fetch() {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map({
            CustomFieldsListItem(entity: $0)
        })
    }

    func tap(item: CustomFieldsListItem) {
        show(item.entity)
    }
}

struct CustomFieldsListItem: ListItem, Identifiable {
    var id: NSManagedObjectID { entity.objectID }
    let entity: CustomFieldEntity
    var title: String { entity.name ?? "" }
}
