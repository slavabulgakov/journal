import SwiftUI
import CoreData
import Combine

final class ActionLinksListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var dataSource: DataSource<ActionLink, ActionLinksListItem>
    var items: [ActionLinksListItem] { dataSource.items }
    var show: (ActionLinksListItem) -> Void
    var _add: () -> AnyPublisher<ActionLinksListItem, Never>
    var title: String = "ActionLinksListViewModel"
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, show: @escaping (ActionLinksListItem) -> Void, add: @escaping () -> AnyPublisher<ActionLinksListItem, Never>) {
        self.context = context
        self.show = show
        self._add = add
        dataSource = DataSource(context: context, fetchRequest: ActionLink.makeSortedUndeletedFetchRequest(), map: ActionLinksListItem.init)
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

    func tap(item: ActionLinksListItem) {
        show(item)
    }

    func edit(item: ActionLinksListItem) {
    }
}
