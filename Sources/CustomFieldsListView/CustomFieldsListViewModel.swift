import SwiftUI
import CoreData
import Combine

final class CustomFieldsListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var dataSource: DataSource<CustomFieldEntity, CustomFieldsListItem>
    var items: [CustomFieldsListItem] { dataSource.items }
    var show: (CustomFieldsListItem?) -> AnyPublisher<CustomFieldsListItem, Never>
    var title: String = "CustomFieldsListViewModel"
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldsListItem?) -> AnyPublisher<CustomFieldsListItem, Never>) {
        self.context = context
        self.show = show
        dataSource = DataSource(context: context, fetchRequest: CustomFieldEntity.sortedFetchRequest, map: CustomFieldsListItem.init)
        super.init()
        dataSource.objectWillChange.sink { _ in
            self.objectWillChange.send()
        }.store(in: &cancellables)
    }

    func add() {
        show(nil).sink(receiveValue: { [weak self] _ in
            self?.fetch()
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    func tap(item: CustomFieldsListItem) {
        _ = show(item)
    }

    func edit(item: CustomFieldsListItem) {
    }
}
