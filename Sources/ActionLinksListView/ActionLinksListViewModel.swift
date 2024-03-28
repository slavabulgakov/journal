import SwiftUI
import CoreData
import Combine

final class ActionLinksListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var dataSource: DataSource<ActionLink, ActionLinksListItem>
    var items: [ActionLinksListItem] { dataSource.items }
    var title: String = "ActionLinksListViewModel"
    private let coordinator: ActionLinksListViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, coordinator: ActionLinksListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context: context, fetchRequest: ActionLink.makeSortedUndeletedFetchRequest(), map: ActionLinksListItem.init)
        super.init()
        dataSource.objectWillChange.sink { [objectWillChange] _ in
            objectWillChange.send()
        }.store(in: &cancellables)
    }

    @MainActor
    func add() {
        coordinator.add().sink(receiveValue: { [weak coordinator] item in
            coordinator?.show(item)
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    @MainActor 
    func tap(item: ActionLinksListItem) {
        coordinator.show(item)
    }

    func edit(item: ActionLinksListItem) {
    }
}
