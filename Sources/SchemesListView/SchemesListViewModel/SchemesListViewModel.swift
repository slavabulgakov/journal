import SwiftUI
import CoreData
import Combine

final class SchemesListViewModel: BaseViewModel, ListViewModel {
    @Published var items = [SchemeListItem]()
    var title: String = "SchemesListViewModel"
    private let coordinator: SchemeListViewCoordinator
    private var dataSource: DataSource<Scheme>

    init(_ context: NSManagedObjectContext, coordinator: SchemeListViewCoordinator, strategy: SchemesListStrategy) {
        self.coordinator = coordinator
        dataSource = DataSource(context, fetchRequest: Scheme.makeDefaultFetchRequest())
        super.init()
        dataSource.mapPublishedItems({ entity in
            SchemeListItem(
                id: entity.id,
                title: entity.name,
                tap: { [weak self] in
                    strategy.tap(entity) { [weak self] saved in
                        if saved {
                            self?.fetch()
                        }
                    }
                }
            )
        }).assign(to: &$items)
    }

    func add() {
        coordinator.edit(item: nil) { [weak self] saved in
            if saved {
                self?.fetch()
            }
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }
}
