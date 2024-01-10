import SwiftUI
import CoreData
import Combine

final class CustomFieldsListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var dataSource: DataSource<CustomFieldEntity, CustomFieldsListItem>
    var items: [CustomFieldsListItem] { dataSource.items }
    var show: (CustomFieldsListItem) -> Void
    var _add: () -> AnyPublisher<CustomFieldsListItem, Never>
    var title: String = "CustomFieldsListViewModel"
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldsListItem) -> Void, add: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>) {
        self.context = context
        self.show = show
        self._add = add
        dataSource = DataSource(context: context, fetchRequest: CustomFieldEntity.makeSortedUndeletedFetchRequest(), map: CustomFieldsListItem.init)
        super.init()
        dataSource.objectWillChange.sink { [objectWillChange] _ in
            objectWillChange.send()
        }.store(in: &cancellables)
    }

    func add() {
        _add().sink(receiveValue: { [weak self] item in
            self?.show(item)
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    func tap(item: CustomFieldsListItem) {
        show(item)
    }

    func edit(item: CustomFieldsListItem) {
    }
}
