import SwiftUI
import CoreData
import Combine

final class SchemesListViewModel: BaseViewModel, ListViewModel {
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    private let coordinator: SchemePickerListViewCoordinator
    private var cancellable: AnyCancellable?
    private var dataSource: DataSource<Scheme>

    init(coreData: CoreData, coordinator: SchemePickerListViewCoordinator, selectScheme: ((Scheme) -> Void)?) {
        self.coordinator = coordinator
        dataSource = DataSource(coreData.viewContext, fetchRequest: Scheme.makeDefaultFetchRequest())
        super.init()
        dataSource.mapPublishedItems({ entity in
            SchemeListItem(
                id: entity.id,
                title: entity.name,
                tap: { [weak self] in
                    guard let self else { return }
                    if let selectScheme {
                        selectScheme(entity)
                    } else {
                        self.cancellable = coordinator.edit(item: entity).sink { [weak self] in
                            self?.fetch()
                        }
                    }
                }
            )
        }).assign(to: &$items)
    }

    func add() {
        cancellable = coordinator.edit(item: nil).sink { [weak self] in
            self?.fetch()
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }
}
