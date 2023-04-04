import SwiftUI
import CoreData

final class CustomFieldsListViewModel: ListViewModel {
    @Published var items = [CustomFieldsListItem]()
    var isAddButtonVisible: Bool { true }
    var show: (CustomFieldEntity) -> Void
    var present: () -> Void
    var title: String = "CustomFieldsListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldEntity) -> Void, present: @escaping () -> Void) {
        self.context = context
        self.show = show
        self.present = present
    }

    func add() {
        present()
    }

    func fetch() throws {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try context.fetch(fetchRequest)
        items = entities.map(CustomFieldsListItem.init)
    }

    func tap(item: CustomFieldsListItem) {
        show(item.entity)
    }
}
