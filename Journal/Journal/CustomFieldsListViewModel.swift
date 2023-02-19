import SwiftUI
import CoreData

final class CustomFieldsListViewModel: ListViewModel {
    @Published var items = [CustomFieldViewModel]()
    var isAddButtonVisible: Bool { true }
    var show: (CustomFieldViewModel) -> Void
    var title: String = "CustomFieldsListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldViewModel) -> Void) {
        self.context = context
        self.show = show
    }

    func add() {
        show(CustomFieldViewModel(context: context, entity: CustomFieldEntity(context: context), showScheme: { _ in }, showCustomField: { _ in }))
    }

    func fetch() {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map({ CustomFieldViewModel(context: context, entity: $0, showScheme: { _ in }, showCustomField: show) })
    }

    func tap(item: CustomFieldViewModel) {
        show(item)
    }
}
