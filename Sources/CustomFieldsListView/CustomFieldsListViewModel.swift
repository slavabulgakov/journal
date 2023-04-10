import SwiftUI
import CoreData

final class CustomFieldsListViewModel: ListViewModel {
    let context: NSManagedObjectContext
    @Published var items = [CustomFieldsListItem]()
    var show: (CustomFieldsListItem?) -> Void
    var title: String = "CustomFieldsListViewModel"

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldsListItem?) -> Void) {
        self.context = context
        self.show = show
    }

    func add() {
        show(nil)
    }

    func fetch() throws {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try context.fetch(fetchRequest)
        items = entities.map(CustomFieldsListItem.init)
    }

    func tap(item: CustomFieldsListItem) {
        show(item)
    }

    func edit(item: CustomFieldsListItem) {
    }
}
