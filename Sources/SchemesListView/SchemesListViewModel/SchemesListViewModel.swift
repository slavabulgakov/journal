import SwiftUI
import CoreData
import Combine

final class SchemesListViewModel: BaseViewModel, ListViewModel {
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    private let coordinator: SchemeListViewCoordinator
    private var cancellable: AnyCancellable?
    private var dataSource: DataSource<Scheme>

    init(context: NSManagedObjectContext, coordinator: SchemeListViewCoordinator, strategy: SchemesListStrategy) {
        self.coordinator = coordinator
        dataSource = DataSource(context, fetchRequest: Scheme.makeDefaultFetchRequest())
        super.init()
        dataSource.mapPublishedItems({ entity in
            SchemeListItem(
                id: entity.id,
                title: entity.name,
                tap: { [weak self] in
                    guard let self else { return }
                    self.cancellable = strategy.tap(entity).sink { [weak self] in
                        self?.fetch()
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
