import SwiftUI
import CoreData
import Combine

final class CustomFieldsListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var items = [CustomFieldsListItem]()
    var show: (CustomFieldsListItem?) -> AnyPublisher<CustomFieldsListItem, Never>
    var title: String = "CustomFieldsListViewModel"
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldsListItem?) -> AnyPublisher<CustomFieldsListItem, Never>) {
        self.context = context
        self.show = show
    }

    func add() {
        cancellable = show(nil).sink(receiveValue: { [weak self] _ in
            self?.fetch()
        })
    }

    func fetch() {
        run {
            let fetchRequest = CustomFieldEntity.sortedFetchRequest
            let entities = try context.fetch(fetchRequest)
            items = entities.map(CustomFieldsListItem.init)
        }
    }

    func tap(item: CustomFieldsListItem) {
        _ = show(item)
    }

    func edit(item: CustomFieldsListItem) {
    }
}
