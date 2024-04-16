import CoreData
import Combine

final class TrashViewModel: BaseViewModel {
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

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    @MainActor 
    func tap(item: TrashItem) {
        coordinator.show(item.entity)
    }

    func recover(item: TrashItem) {
        run {
            item.entity.recoverUserDeletion()
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }

    func delete(item: TrashItem) {
        run {
            context.delete(item.entity)
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }
}
