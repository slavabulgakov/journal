import CoreData
import Combine

final class TrashViewModel: BaseViewModel, ListViewModel {
    typealias Item = TrashItem
    var title: String = "Trash"
    var context: NSManagedObjectContext
    var items: [TrashItem] {
        dataSource.items
    }
    @Published var dataSource: DataSource<Note, TrashItem>
    private let coordinator: TrashViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, coordinator: TrashViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        let request = Note.makeBaseFetchRequest(format: "\(Constants.deletedByUserFieldName) != nil")
        dataSource = DataSource(context: context, fetchRequest: request, map: TrashItem.init)
        super.init()
        dataSource.objectWillChange.sink(receiveValue: { [objectWillChange] _ in
            objectWillChange.send()
        }).store(in: &cancellables)
    }

    @MainActor
    func add() {
    }

    @MainActor
    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    func tap(item: TrashItem) {
        coordinator.show(item.entity)
    }

    func edit(item: TrashItem) {
    }
}
