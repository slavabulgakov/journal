import CoreData
import Combine

final class TrashViewModel: BaseViewModel {
    typealias Item = TrashItem
    var title: String = "Trash"
    var context: NSManagedObjectContext
    @Published var items = [TrashItem]()
    private let dataSource: DataSource<Note>
    private let coordinator: TrashViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(_ context: NSManagedObjectContext, coordinator: TrashViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        let request = Note.makeBaseFetchRequest(format: "\(Constants.deletedByUserFieldName) != nil")
        dataSource = DataSource(context, fetchRequest: request)
        super.init()
        dataSource.mapPublishedItems(TrashItem.init).assign(to: &$items)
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
